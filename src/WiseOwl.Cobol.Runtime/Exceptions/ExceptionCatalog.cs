// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>The fatality category of an exception condition (ISO/IEC 1989:2023 §2023:14.6.13.1.6 Table 13, the
/// "Cat" column): nonfatal, fatal, or implementor-defined. A level-1/level-2 name has no category of its own
/// (only level-3 names carry exception status indicators, §2023:14.6.13.1.1).</summary>
public enum EcFatality
{
    /// <summary>Nonfatal (Table 13 "NF"): handled per §2023:14.6.13.1.4 (continue when unhandled).</summary>
    Nonfatal,
    /// <summary>Fatal: handled per §2023:14.6.13.1.3 (abnormal run-unit termination when unhandled).</summary>
    Fatal,
    /// <summary>Implementor-defined ("Imp"). This implementation defines every EC-*-IMP as fatal (loud-failure doctrine; the implementor latitude of §2023:14.6.13.1.1)
    /// except EC-SCREEN-IMP, which the rules of the screen
    /// statements process as a nonfatal condition (<see cref="ExceptionCatalog.ScreenImplementor"/>);
    /// <see cref="EcInfo.IsFatal"/> answers for a name.</summary>
    Imp,
    /// <summary>A level-1/level-2 hierarchy name, enables/selects only, never raised itself (§2023:14.6.13.1.1:
    /// "Only the lowest level exception-names are associated with exception status indicators").</summary>
    Hierarchy,
}

/// <summary>One exception-name row (ISO §2023:14.6.13.1.6 Table 13): the canonical name, its level (1/2/3), its
/// level-2 parent (level-3 rows only), its fatality, and the ISO edition that introduced it (the binder's
/// edition gate; 2002 is the edition that introduced exception conditions, 2014 and 2023 added further names).</summary>
/// <param name="Name">The exception-name, in capital letters.</param>
/// <param name="Level">1 for EC-ALL, 2 for a family such as EC-I-O, 3 for a condition.</param>
/// <param name="Level2Parent">The family of a level-3 name; null for the others.</param>
/// <param name="Fatality">Whether Table 13 calls the condition fatal, nonfatal or implementor-defined.</param>
/// <param name="IntroducedIn">The first edition that has the name, as its year.</param>
public readonly record struct EcInfo(string Name, int Level, string? Level2Parent, EcFatality Fatality, int IntroducedIn)
{
    /// <summary>Is a raise of this condition processed as fatal (ISO §2023:14.6.13.1.3) rather than nonfatal
    /// (§2023:14.6.13.1.4)? Table 13's "F" rows, plus the "Imp" rows this implementation defines as fatal
    /// (<see cref="EcFatality.Imp"/>): every one but <see cref="ExceptionCatalog.ScreenImplementor"/>. The one spelling of
    /// that test: every emitter and binder that needs a condition's disposition asks here rather than re-deriving it from
    /// <see cref="Fatality"/>.</summary>
    public bool IsFatal =>
        Fatality is EcFatality.Fatal || (Fatality is EcFatality.Imp && !string.Equals(Name, ExceptionCatalog.ScreenImplementor, StringComparison.Ordinal));

    /// <summary>The condition by which the executing statement's checking for this name reaches the run time (<see cref="CheckingFlags"/>), or null for a name
    /// whose every raise site is told at compile time.</summary>
    public CheckedCondition? Gate { get; init; }

    /// <summary>True for a condition a raise site inside a statement throws whether or not <see cref="Gate"/> is set: the compiler chose the raising kernel, or
    /// told the runtime call to raise, because checking is enabled at the statement. The statement guard then catches it and sets no bit. The size error
    /// conditions are thrown so (§2023:14.7.5: the condition "may occur as a result of … the evaluation of an arithmetic expression", in a condition, an argument
    /// or a subscript as in an arithmetic statement; <c>CobolSizeError</c>), and the locate miss of an address identifier's operand (§2023:8.4.3.12.4 GR4,
    /// §2023:8.4.3.13.4 GR4, §2023:14.9.39.4 GR14).</summary>
    public bool ThrownByOperand { get; init; }

    /// <summary>What a nonfatal condition's own rule says of the interrupted operation once a procedure has run for it.</summary>
    internal AfterProcedure After { get; init; }
}

/// <summary>
/// The exception-name catalog: the one machine form of ISO/IEC 1989:2023 §2023:14.6.13.1.6 Table 13 plus the
/// three-level hierarchy of §2023:14.6.13.1.1: level-1 <c>EC-ALL</c>; the level-2 family names; level-3 = level-2 +
/// suffix (only level-3 names carry exception status indicators). The catalog is NAME-keyed (not an enum): the
/// open-ended <c>EC-USER-*</c> family (§2023:14.6.13.1.1, always nonfatal, user-defined by mention) makes the NAME the
/// canonical identity of an EC; a closed enum would need a parallel name channel, two representations for one
/// concept. The implementor-defined <c>EC-IMP-*suffix</c> family is closed: §2023:14.6.13.1.1
/// leaves "the implementor [to define] the action to be taken, the fatality, and when any of these exceptions are
/// raised", and this implementation defines none (docs/conformance DOC-A.1-99), so no EC-IMP-suffix name exists
/// to resolve. Compile-time consumers
/// (TURN expansion, RAISE/USE-F3 validation, edition gating) and the runtime (last-exception state, the generated
/// <c>__EcDispatch</c> selector's level-2 matching) share this table.
/// </summary>
[GeneratedCodeCallable]
public static class ExceptionCatalog
{
    /// <summary>The level-1 name (§2023:14.6.13.1.1).</summary>
    public const string EcAll = "EC-ALL";

    /// <summary>The edition that introduced exception-names (§2002:14.5.12.1): ANSI X3.23-1985 has none, so every name of the
    /// catalog is introduced in this edition or a later one.</summary>
    public const int ModelIntroducedIn = 2002;

    /// <summary>EC-SCREEN-IMP, the one "Imp" row of Table 13 this implementation defines as nonfatal
    /// (docs/conformance DOC-A.1-100). The screen format of ACCEPT and of DISPLAY sets it with CRT status 9001 or 9002
    /// (DOC-A.1-41), and the rules of those statements leave no fatal disposition for it: with no ON EXCEPTION phrase and no
    /// exception processing procedure, "If the EC-DATA-INCOMPATIBLE exception condition does not exist, control is
    /// transferred to the end of the ACCEPT statement" (§2023:14.9.1.4 GR25 c 2), and an unsuccessful DISPLAY likewise
    /// (§2023:14.9.11.4 GR18 c). A fatal EC-SCREEN-IMP would end the run unit where those rules continue it.</summary>
    public const string ScreenImplementor = "EC-SCREEN-IMP";

    /// <summary>ISO §2023:13.18.34.4 GR6b 2's exception-name, <i>"the EC-I-O-LINAGE exception condition is set to
    /// exist"</i> (Table 13: Fatal). It is the one EC-I-O level-3 name a rule names outright rather than
    /// leaving to §2023:9.1.13.1's status→EC correspondence, which has no entry for it, so the connector that detects
    /// the violation has to say the name (<c>FileConnector.IoConditionName</c>) and not only the status. Spelled
    /// once, here, because the raise site (<c>SequentialConnector</c>) and the mask
    /// (<see cref="IoMaskNames"/>) must agree on it exactly.</summary>
    public const string IoLinage = "EC-I-O-LINAGE";

    /// <summary>ISO §2023:14.9.51.4 GR27a's two exception-names, <i>"If the end-of-page condition was caused by the
    /// action in General rule 26a, the EC-I-O-EOP-OVERFLOW exception condition is set to exist. If the end-of-page
    /// condition was caused by the action in General rule 26b, the EC-I-O-EOP exception condition is set to
    /// exist."</i> (Table 13: both Nonfatal.) Named outright by the rule, like <see cref="IoLinage"/>, and riding a
    /// successful status ("the WRITE statement is successful"), so §2023:9.1.13.1's correspondence could never reach
    /// them; spelled once here for the raise site (<c>LinageControl.PositionOnLogicalPage</c>), the mask
    /// (<see cref="IoMaskNames"/>) and the hook's END-OF-PAGE suppression (<see cref="IsEndOfPage"/>).</summary>
    public const string IoEop = "EC-I-O-EOP";

    /// <summary>See <see cref="IoEop"/>.</summary>
    public const string IoEopOverflow = "EC-I-O-EOP-OVERFLOW";

    // The names a size error carries: spelled once, here, and raised only through the named factories of
    // CobolSizeError (its constructor is private), so a raise site names the condition and a mistyped EC name does not compile.
    internal const string SizeOverflow = "EC-SIZE-OVERFLOW";
    internal const string SizeUnderflow = "EC-SIZE-UNDERFLOW";
    internal const string SizeTruncation = "EC-SIZE-TRUNCATION";
    internal const string SizeZeroDivide = "EC-SIZE-ZERO-DIVIDE";
    internal const string SizeExponentiation = "EC-SIZE-EXPONENTIATION";

    /// <summary>The EC-SIZE conditions an arithmetic operation raises (§2023:14.7.5, §2002:14.6.4): the binder's ambient EC-SIZE
    /// family and the names an arithmetic statement with a SIZE ERROR phrase checks for itself (the phrase enables checking for
    /// "the arithmetic operations", so the statement records whichever of them its kernel raised).</summary>
    public static readonly string[] SizeErrorNames = [SizeTruncation, SizeOverflow, SizeUnderflow, SizeZeroDivide, SizeExponentiation];

    // The EC-MCS names the message control protocol speaks. Spelled once, here, so
    // the runtime's frames and results name them by constant. The SEND and RECEIVE rows of StatementRaiseDeclarations.NodeKindRaises declare them.
    internal const string McsNoServer = "EC-MCS-NO-SERVER";
    internal const string McsNoRequester = "EC-MCS-NO-REQUESTER";
    internal const string McsInvalidTag = "EC-MCS-INVALID-TAG";
    internal const string McsMessageLength = "EC-MCS-MESSAGE-LENGTH";
    internal const string McsRequestorFailed = "EC-MCS-REQUESTOR-FAILED";
    internal const string McsAbnormalTermination = "EC-MCS-ABNORMAL-TERMINATION";
    internal const string McsNormalTermination = "EC-MCS-NORMAL-TERMINATION";
    internal const string McsImp = "EC-MCS-IMP";

    /// <summary>Is <paramref name="ecName"/> one of GR27 a)'s end-of-page conditions: the conditions a WRITE's
    /// own END-OF-PAGE phrase takes precedence over (§2023:14.9.51.4 GR27 b)-d))?</summary>
    /// <param name="ecName">The exception-name, or null for none.</param>
    [GeneratedCodeCallable]
    public static bool IsEndOfPage(string? ecName) =>
        CobolNames.Same(ecName, IoEop)
        || CobolNames.Same(ecName, IoEopOverflow);

    // ── The level-2 family names (§2023:14.6.13.1.1, 23 names + EC-CONTINUE) ───────────────────────────────────────
    // NOTE: the §2023:14.6.13.1.1 prose lists 23 level-2 names and omits EC-CONTINUE, yet Table 13 carries the
    // EC-CONTINUE family (EC-CONTINUE-IMP / EC-CONTINUE-LESS-THAN-ZERO, the 2023 CONTINUE AFTER
    // addition). The table governs (it names the conditions); EC-CONTINUE is treated as a
    // level-2 name introduced in 2023.
    private static readonly string[] Level2Names =
    [
        "EC-ARGUMENT", "EC-BOUND", "EC-CONTINUE", "EC-DATA", "EC-EXTERNAL", "EC-FLOW", "EC-FUNCTION", "EC-I-O",
        "EC-IMP", "EC-LOCALE", "EC-MCS", "EC-OO", "EC-ORDER", "EC-OVERFLOW", "EC-PROGRAM", "EC-RANGE",
        "EC-RAISING", "EC-REPORT", "EC-SCREEN", "EC-SIZE", "EC-SORT-MERGE", "EC-STORAGE", "EC-USER", "EC-VALIDATE",
    ];

    private static readonly Dictionary<string, EcInfo> Table = Build();

    private static Dictionary<string, EcInfo> Build()
    {
        var t = new Dictionary<string, EcInfo>(CobolNames.Comparer);
        t[EcAll] = new EcInfo(EcAll, 1, null, EcFatality.Hierarchy, ModelIntroducedIn);
        foreach (string l2 in Level2Names)
            t[l2] = new EcInfo(l2, 2, null, EcFatality.Hierarchy, l2 is "EC-CONTINUE" or "EC-MCS" or "EC-EXTERNAL" ? 2023 : l2 is "EC-FUNCTION" ? 2014 : ModelIntroducedIn);

        // Level-3 rows: ISO §2023:14.6.13.1.6 Table 13 in table order. IntroducedIn is the first edition whose own exception-name
        // list carries the name (§2002:14.5.12.1, §2014:14.6.12.1, §2023:14.6.13.1): 2002 = the EC model's
        // introduction edition; 2014 = the names §2014 lists and §2002 lacks (EC-FUNCTION and its children,
        // the dynamic-capacity-table names EC-BOUND-OVERFLOW/-SET/-TABLE-LIMIT and EC-FLOW-SEARCH, EC-DATA-NOT-FINITE,
        // EC-DATA-OVERFLOW, EC-OO-ARG-OMITTED); 2023 = the names §2014 lacks (EC-BOUND-FUNC-RET-VALUE, EC-FUNCTION-IMP, EC-MCS-*,
        // EC-FLOW-APPLY-COMMIT/-COMMIT/-ROLLBACK, EC-CONTINUE-*, EC-EXTERNAL-*, EC-I-O-WARNING, EC-I-O-RECORD-CONTENT). The
        // IntroducedIn is observably inert where the enabling construct is itself edition-gated (a dynamic-capacity table
        // cannot exist below 2014 to overflow), but a written name is gated by it (ExceptionNameRule.Window).
        void L3(string name, EcFatality f, int introduced = ModelIntroducedIn, CheckedCondition? gate = null, bool thrown = false,
            AfterProcedure after = AfterProcedure.LeavesTheStatement) =>
            t[name] = new EcInfo(name, 3, Level2OfName(name), f, introduced) { Gate = gate, ThrownByOperand = thrown, After = after };

        L3("EC-ARGUMENT-FUNCTION", EcFatality.Fatal, gate: CheckedCondition.ArgumentFunction);
        L3("EC-ARGUMENT-IMP", EcFatality.Imp);
        L3("EC-BOUND-FUNC-RET-VALUE", EcFatality.Nonfatal, 2023);
        L3("EC-BOUND-IMP", EcFatality.Imp);
        L3("EC-BOUND-ODO", EcFatality.Fatal, gate: CheckedCondition.BoundOdo);
        L3("EC-BOUND-OVERFLOW", EcFatality.Nonfatal, 2014, gate: CheckedCondition.BoundOverflow, after: AfterProcedure.GoesOnAfterResumeNext);   // dynamic-capacity tables: §2023:8.5.1.9 (COBOL-2014)
        L3("EC-BOUND-PTR", EcFatality.Fatal, gate: CheckedCondition.BoundPtr);
        L3("EC-BOUND-REF-MOD", EcFatality.Fatal, gate: CheckedCondition.BoundRefMod);
        L3("EC-BOUND-SET", EcFatality.Nonfatal, 2014, gate: CheckedCondition.BoundSet, after: AfterProcedure.GoesOnEitherWay);
        L3("EC-BOUND-SUBSCRIPT", EcFatality.Fatal, gate: CheckedCondition.BoundSubscript);
        L3("EC-BOUND-TABLE-LIMIT", EcFatality.Fatal, 2014, gate: CheckedCondition.BoundTableLimit);
        L3("EC-CONTINUE-IMP", EcFatality.Imp, 2023);
        L3("EC-CONTINUE-LESS-THAN-ZERO", EcFatality.Nonfatal, 2023);
        L3("EC-DATA-CONVERSION", EcFatality.Nonfatal, gate: CheckedCondition.DataConversion);
        L3("EC-DATA-IMP", EcFatality.Imp);
        L3("EC-DATA-INCOMPATIBLE", EcFatality.Fatal, gate: CheckedCondition.DataIncompatible);
        L3("EC-DATA-NOT-FINITE", EcFatality.Fatal, 2014, gate: CheckedCondition.DataNotFinite);
        L3("EC-DATA-OVERFLOW", EcFatality.Fatal, 2014, gate: CheckedCondition.DataOverflow);
        L3("EC-DATA-PTR-NULL", EcFatality.Fatal, gate: CheckedCondition.DataPtrNull);
        L3("EC-EXTERNAL-DATA-MISMATCH", EcFatality.Fatal, 2023, gate: CheckedCondition.ExternalDataMismatch);
        L3("EC-EXTERNAL-FILE-MISMATCH", EcFatality.Fatal, 2023, gate: CheckedCondition.ExternalFileMismatch);
        L3("EC-EXTERNAL-FORMAT-CONFLICT", EcFatality.Fatal, 2023, gate: CheckedCondition.ExternalFormatConflict);
        L3("EC-EXTERNAL-IMP", EcFatality.Imp, 2023);
        L3("EC-FLOW-APPLY-COMMIT", EcFatality.Fatal, 2023, gate: CheckedCondition.FlowApplyCommit);
        L3("EC-FLOW-COMMIT", EcFatality.Fatal, 2023, gate: CheckedCondition.FlowCommit);
        L3("EC-FLOW-GLOBAL-EXIT", EcFatality.Fatal, gate: CheckedCondition.FlowGlobalExit);
        L3("EC-FLOW-GLOBAL-GOBACK", EcFatality.Fatal, gate: CheckedCondition.FlowGlobalGoback);
        L3("EC-FLOW-IMP", EcFatality.Imp);
        L3("EC-FLOW-RELEASE", EcFatality.Fatal, gate: CheckedCondition.FlowRelease);
        L3("EC-FLOW-REPORT", EcFatality.Fatal, gate: CheckedCondition.FlowReport);
        L3("EC-FLOW-RETURN", EcFatality.Fatal, gate: CheckedCondition.FlowReturn);
        L3("EC-FLOW-ROLLBACK", EcFatality.Fatal, 2023, gate: CheckedCondition.FlowRollback);
        L3("EC-FLOW-SEARCH", EcFatality.Fatal, 2014, gate: CheckedCondition.FlowSearch);
        L3("EC-FLOW-USE", EcFatality.Fatal, gate: CheckedCondition.FlowUse);
        L3("EC-FUNCTION-ARG-OMITTED", EcFatality.Fatal, 2014, gate: CheckedCondition.FunctionArgOmitted);
        L3("EC-FUNCTION-IMP", EcFatality.Imp, 2023);
        L3("EC-FUNCTION-NOT-FOUND", EcFatality.Fatal, 2014, thrown: true);
        L3("EC-FUNCTION-PTR-INVALID", EcFatality.Fatal, 2014, thrown: true);
        L3("EC-FUNCTION-PTR-NULL", EcFatality.Fatal, 2014);
        L3("EC-I-O-AT-END", EcFatality.Nonfatal);
        L3(IoEop, EcFatality.Nonfatal);
        L3(IoEopOverflow, EcFatality.Nonfatal);
        L3("EC-I-O-FILE-SHARING", EcFatality.Nonfatal);
        L3("EC-I-O-IMP", EcFatality.Imp);
        L3("EC-I-O-INVALID-KEY", EcFatality.Nonfatal);
        L3(IoLinage, EcFatality.Fatal);
        L3("EC-I-O-LOGIC-ERROR", EcFatality.Fatal);
        L3("EC-I-O-PERMANENT-ERROR", EcFatality.Fatal);
        L3("EC-I-O-RECORD-CONTENT", EcFatality.Fatal, 2023);
        L3("EC-I-O-RECORD-OPERATION", EcFatality.Nonfatal);
        L3("EC-I-O-WARNING", EcFatality.Nonfatal, 2023);
        L3("EC-LOCALE-IMP", EcFatality.Imp);
        L3("EC-LOCALE-INCOMPATIBLE", EcFatality.Fatal, gate: CheckedCondition.LocaleIncompatible);
        L3("EC-LOCALE-INVALID", EcFatality.Fatal, gate: CheckedCondition.LocaleInvalid);
        L3("EC-LOCALE-INVALID-PTR", EcFatality.Fatal, gate: CheckedCondition.LocaleInvalidPtr);
        L3("EC-LOCALE-MISSING", EcFatality.Fatal, gate: CheckedCondition.LocaleMissing);
        L3("EC-LOCALE-SIZE", EcFatality.Fatal, gate: CheckedCondition.LocaleSize);
        L3("EC-MCS-ABNORMAL-TERMINATION", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-IMP", EcFatality.Imp, 2023);
        L3("EC-MCS-INVALID-TAG", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-MESSAGE-LENGTH", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-NO-REQUESTER", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-NO-SERVER", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-NORMAL-TERMINATION", EcFatality.Nonfatal, 2023);
        L3("EC-MCS-REQUESTOR-FAILED", EcFatality.Nonfatal, 2023);
        L3("EC-OO-ARG-OMITTED", EcFatality.Fatal, 2014, gate: CheckedCondition.OoArgOmitted);
        L3("EC-OO-CONFORMANCE", EcFatality.Fatal, gate: CheckedCondition.OoConformance);
        L3("EC-OO-EXCEPTION", EcFatality.Fatal);
        L3("EC-OO-IMP", EcFatality.Imp);
        L3("EC-OO-METHOD", EcFatality.Fatal, gate: CheckedCondition.OoMethod);
        L3("EC-OO-NULL", EcFatality.Fatal, gate: CheckedCondition.OoNull);
        L3("EC-OO-RESOURCE", EcFatality.Fatal, gate: CheckedCondition.OoResource);
        L3("EC-OO-UNIVERSAL", EcFatality.Fatal, gate: CheckedCondition.OoUniversal);
        L3("EC-ORDER-IMP", EcFatality.Imp);
        L3("EC-ORDER-NOT-SUPPORTED", EcFatality.Fatal, gate: CheckedCondition.OrderNotSupported);
        L3("EC-OVERFLOW-IMP", EcFatality.Imp);
        L3("EC-OVERFLOW-STRING", EcFatality.Nonfatal);
        L3("EC-OVERFLOW-UNSTRING", EcFatality.Nonfatal);
        L3("EC-PROGRAM-ARG-MISMATCH", EcFatality.Fatal);
        L3("EC-PROGRAM-ARG-OMITTED", EcFatality.Fatal, gate: CheckedCondition.ProgramArgOmitted);
        L3("EC-PROGRAM-CANCEL-ACTIVE", EcFatality.Fatal);
        L3("EC-PROGRAM-IMP", EcFatality.Imp);
        L3("EC-PROGRAM-NOT-FOUND", EcFatality.Fatal, thrown: true);
        L3("EC-PROGRAM-PTR-NULL", EcFatality.Fatal);
        L3("EC-PROGRAM-RECURSIVE-CALL", EcFatality.Fatal);
        L3("EC-PROGRAM-RESOURCES", EcFatality.Fatal);
        L3("EC-RAISING-IMP", EcFatality.Imp);
        L3("EC-RAISING-NOT-SPECIFIED", EcFatality.Fatal);
        L3("EC-RANGE-IMP", EcFatality.Imp);
        L3("EC-RANGE-INDEX", EcFatality.Fatal, gate: CheckedCondition.RangeIndex);
        L3("EC-RANGE-INSPECT-SIZE", EcFatality.Fatal, gate: CheckedCondition.RangeInspectSize);
        L3("EC-RANGE-INVALID", EcFatality.Nonfatal, gate: CheckedCondition.RangeInvalid, after: AfterProcedure.GoesOn);
        L3("EC-RANGE-PERFORM-VARYING", EcFatality.Fatal, gate: CheckedCondition.RangePerformVarying);
        L3("EC-RANGE-PTR", EcFatality.Fatal, gate: CheckedCondition.RangePtr);
        L3("EC-RANGE-SEARCH-INDEX", EcFatality.Nonfatal);
        L3("EC-RANGE-SEARCH-NO-MATCH", EcFatality.Nonfatal);
        L3("EC-REPORT-ACTIVE", EcFatality.Fatal, gate: CheckedCondition.ReportActive);
        L3("EC-REPORT-COLUMN-OVERLAP", EcFatality.Nonfatal, gate: CheckedCondition.ReportColumnOverlap);
        L3("EC-REPORT-FILE-MODE", EcFatality.Fatal, gate: CheckedCondition.ReportFileMode);
        L3("EC-REPORT-IMP", EcFatality.Imp);
        L3("EC-REPORT-INACTIVE", EcFatality.Fatal, gate: CheckedCondition.ReportInactive);
        L3("EC-REPORT-LINE-OVERLAP", EcFatality.Nonfatal, gate: CheckedCondition.ReportLineOverlap);
        L3("EC-REPORT-NOT-TERMINATED", EcFatality.Nonfatal, gate: CheckedCondition.ReportNotTerminated, after: AfterProcedure.GoesOn);
        L3("EC-REPORT-PAGE-LIMIT", EcFatality.Nonfatal, gate: CheckedCondition.ReportPageLimit);
        L3("EC-REPORT-PAGE-WIDTH", EcFatality.Nonfatal, gate: CheckedCondition.ReportPageWidth);
        L3("EC-REPORT-SUM-SIZE", EcFatality.Fatal, gate: CheckedCondition.ReportSumSize);
        L3("EC-REPORT-VARYING", EcFatality.Fatal, gate: CheckedCondition.ReportVarying);
        L3("EC-SCREEN-FIELD-OVERLAP", EcFatality.Nonfatal);
        L3("EC-SCREEN-IMP", EcFatality.Imp);
        L3("EC-SCREEN-ITEM-TRUNCATED", EcFatality.Nonfatal);
        L3("EC-SCREEN-LINE-NUMBER", EcFatality.Nonfatal);
        L3("EC-SCREEN-STARTING-COLUMN", EcFatality.Nonfatal);
        L3("EC-SIZE-ADDRESS", EcFatality.Fatal, gate: CheckedCondition.SizeAddress);
        L3("EC-SIZE-EXPONENTIATION", EcFatality.Fatal, thrown: true);
        L3("EC-SIZE-IMP", EcFatality.Imp);
        L3("EC-SIZE-OVERFLOW", EcFatality.Fatal, gate: CheckedCondition.SizeOverflow, thrown: true);
        L3("EC-SIZE-TRUNCATION", EcFatality.Fatal, gate: CheckedCondition.SizeTruncation, thrown: true);
        L3("EC-SIZE-UNDERFLOW", EcFatality.Fatal, gate: CheckedCondition.SizeUnderflow, thrown: true);
        L3("EC-SIZE-ZERO-DIVIDE", EcFatality.Fatal, thrown: true);
        L3("EC-SORT-MERGE-ACTIVE", EcFatality.Fatal, gate: CheckedCondition.SortMergeActive);
        L3("EC-SORT-MERGE-FILE-OPEN", EcFatality.Fatal, gate: CheckedCondition.SortMergeFileOpen);
        L3("EC-SORT-MERGE-IMP", EcFatality.Imp);
        L3("EC-SORT-MERGE-RELEASE", EcFatality.Fatal, gate: CheckedCondition.SortMergeRelease);
        L3("EC-SORT-MERGE-RETURN", EcFatality.Fatal, gate: CheckedCondition.SortMergeReturn);
        L3("EC-SORT-MERGE-SEQUENCE", EcFatality.Fatal, gate: CheckedCondition.SortMergeSequence);
        L3("EC-STORAGE-IMP", EcFatality.Imp);
        L3("EC-STORAGE-NOT-ALLOC", EcFatality.Nonfatal);
        L3("EC-STORAGE-NOT-AVAIL", EcFatality.Nonfatal, gate: CheckedCondition.StorageNotAvail, after: AfterProcedure.GoesOn);
        // The EC-VALIDATE family is obsolete in 2023 (Table 13 NOTE).
        L3("EC-VALIDATE-CONTENT", EcFatality.Nonfatal);
        L3("EC-VALIDATE-FORMAT", EcFatality.Nonfatal);
        L3("EC-VALIDATE-IMP", EcFatality.Imp);
        L3("EC-VALIDATE-RELATION", EcFatality.Nonfatal);
        L3("EC-VALIDATE-VARYING", EcFatality.Fatal);
        return t;
    }

    /// <summary>The row of each <see cref="CheckedCondition"/>, by its value.</summary>
    private static readonly EcInfo[] Gated = GatedRows();

    private static EcInfo[] GatedRows()
    {
        var conditions = Enum.GetValues<CheckedCondition>();
        var rows = new EcInfo[conditions.Length];
        foreach (var row in Table.Values)
            if (row.Gate is { } condition)
                rows[(int)condition] = rows[(int)condition].Name is null ? row
                    : throw new InvalidOperationException($"{condition} is the gate of {rows[(int)condition].Name} and of {row.Name}");
        foreach (var condition in conditions)
            if (rows[(int)condition].Name is null) throw new InvalidOperationException($"no exception-name has the gate {condition}");
        return rows;
    }

    /// <summary>The exception-name, fatality and rules of <paramref name="condition"/>.</summary>
    /// <param name="condition">The condition.</param>
    public static EcInfo Of(CheckedCondition condition) => Gated[(int)condition];

    /// <summary>Is a raise of <paramref name="name"/> processed as fatal (<see cref="EcInfo.IsFatal"/>)? A name that is no exception-name is: the
    /// loud-failure doctrine.</summary>
    /// <param name="name">The exception-name, in any case.</param>
    public static bool IsFatal(string name) => !TryGet(name, out var info) || info.IsFatal;

    /// <summary>Look up a name's catalog row. Handles the Table 13 fixed names AND the one open family: an
    /// <c>EC-USER-suffix</c> (always nonfatal, §2023:14.6.13.1.1: "The name is defined by specifying it anywhere that an
    /// exception-name may be specified") with a valid suffix (basic letters/digits/hyphen/underscore, not ending in
    /// hyphen or underscore) resolves to a synthesized level-3 row. An <c>EC-IMP-suffix</c> does NOT: it is
    /// defined by the implementor, this implementation defines none (DOC-A.1-99), so it names no exception condition
    /// and returns false like any other unknown name. Unknown names return false.</summary>
    /// <param name="name">The exception-name, in any case.</param>
    /// <param name="info">The row; its default when the answer is false.</param>
    public static bool TryGet(string name, out EcInfo info)
    {
        if (Table.TryGetValue(name, out info)) return true;
        string upper = CobolNames.UpperFold(name);
        if (upper.StartsWith("EC-USER-", StringComparison.Ordinal) && ValidOpenSuffix(upper["EC-USER-".Length..]))
        {
            info = new EcInfo(upper, 3, "EC-USER", EcFatality.Nonfatal, 2002);
            return true;
        }
        return false;
    }

    /// <summary>Does <paramref name="name"/> have the form of an implementor-defined level-3 name: <c>EC-IMP-</c> then
    /// a valid suffix (§2023:14.6.13.1.1)? A statement about spelling only, never about existence: no such name is
    /// catalogued (<see cref="TryGet"/> refuses it), but the standard still reserves the family in compiler
    /// directives (§2023:8.12, "all of the exception-names specified in 14.6.13.1", which lists EC-IMP-<i>suffix</i>), so
    /// <c>CompilerDirectiveWords.IsReserved</c> asks this.</summary>
    /// <param name="name">The word to test, in any case.</param>
    public static bool IsImplementorSuffixForm(string name) =>
        CobolNames.StartsWith(name, "EC-IMP-") && ValidOpenSuffix(name["EC-IMP-".Length..]);

    /// <summary>The §2023:14.6.13.1.1 open-suffix character rule: basic letters, basic digits, hyphen and underscore;
    /// the hyphen or underscore shall not be the last character.</summary>
    private static bool ValidOpenSuffix(string suffix) =>
        suffix.Length > 0
        && suffix.All(c => char.IsAsciiLetterOrDigit(c) || c is '-' or '_')
        && suffix[^1] is not ('-' or '_');

    /// <summary>The level-2 parent of a level-3 exception-name (longest-prefix match over the level-2 family
    /// names, so <c>EC-I-O-AT-END</c> → <c>EC-I-O</c>, not <c>EC-IMP</c>; <c>EC-SORT-MERGE-ACTIVE</c> →
    /// <c>EC-SORT-MERGE</c>). Null when the name is not under any family. Used by the generated
    /// <c>__EcDispatch</c> selector's level-2 tiers (ISO §2023:14.9.49.4 GR3d/GR3f).</summary>
    /// <param name="level3Name">The level-3 exception-name.</param>
    public static string? Level2OfName(string level3Name)
    {
        string? best = null;
        foreach (string l2 in Level2Names)
            if (CobolNames.StartsWith(level3Name, l2 + "-")
                && (best is null || l2.Length > best.Length))
                best = l2;
        return best;
    }

    /// <summary>True when <paramref name="level3Name"/> falls under <paramref name="level2Name"/>
    /// (§2023:14.9.49.4 GR3d/f selection; case-insensitive, longest-family-prefix discipline).</summary>
    /// <param name="level3Name">The level-3 exception-name.</param>
    /// <param name="level2Name">The name of the family.</param>
    [GeneratedCodeCallable]
    public static bool UnderLevel2(string level3Name, string level2Name) =>
        CobolNames.Same(Level2OfName(level3Name), level2Name);

    /// <summary>True when <paramref name="name"/> begins with the COBOL characters <c>EC-I-O</c>
    /// (the §2023:14.9.49.3 SR13 / §2023:7.3.25.3 SR4 file-association test).</summary>
    /// <param name="name">The exception-name, in any case.</param>
    [GeneratedCodeCallable]
    public static bool IsIoName(string name) => CobolNames.StartsWith(name, "EC-I-O");

    /// <summary>Does a <c>&gt;&gt;TURN</c> directive naming <paramref name="directiveName"/> cover level-3
    /// <paramref name="level3"/> in the edition <paramref name="dialectLevel"/>: the hierarchy expansion, written once.
    /// EC-ALL covers every name except EC-I-O-WARNING (§2023:7.3.25.4 GR2); a level-2 name covers its level-3 children
    /// except EC-I-O-WARNING (GR3); EC-I-O-WARNING toggles only when named explicitly (GR4).
    /// <para>The expansion is the edition's own list. EC-ALL stands for "all exception-names" and a level-2 name for "all
    /// exception-names that are subordinate to that level-2 exception-name" (§2002:7.2.19.3 GR2/GR3, §2014:7.3.20.3 GR2/GR3,
    /// §2023:7.3.25.4 GR2/GR3), and the exception-names are those the edition lists (§2002:14.5.12.1, §2014:14.6.12.1,
    /// §2023:14.6.13.1). A level-3 name a later edition introduced (<see cref="EcInfo.IntroducedIn"/>) is none of a COBOL-2002
    /// program's names: <c>&gt;&gt;TURN EC-DATA CHECKING ON</c> at 2002 enables EC-DATA-CONVERSION, -IMP, -incompatible and
    /// -PTR-NULL, never the EC-DATA-OVERFLOW that §2014 added. An uncatalogued name is no exception-name at any edition. A
    /// directive that names a level-3 name covers it outright; that the name exists at the edition is the directive's syntax
    /// rule (<c>ExceptionNameRule.Window</c>), asked before any fold.</para>
    /// <para>It lives in the catalog rather than in the compiler's <c>TurnState</c> because two folds ask it:
    /// the compile-time one (a statement whose raised name is known at bind) and the run-time one
    /// (<see cref="EcCheckingProfile"/>, which §2023:14.9.18.4 GR1b needs to ask the activating element about a name a
    /// callee chooses at run time). Two copies of an expansion rule is how the two answers would come to disagree.</para></summary>
    /// <param name="directiveName">The exception-name the directive gives, of any level.</param>
    /// <param name="level3">The level-3 exception-name that is raised.</param>
    /// <param name="dialectLevel">The edition as its year.</param>
    public static bool DirectiveCovers(string directiveName, string level3, int dialectLevel)
    {
        if (CobolNames.Same(directiveName, level3)) return true;
        if (CobolNames.Same(level3, "EC-I-O-WARNING")) return false;   // explicit only (GR4)
        if (!TryGet(level3, out var named) || !DialectBehaviors.HasBegun(named.IntroducedIn, dialectLevel)) return false;   // not a name of this edition
        if (CobolNames.Same(directiveName, EcAll)) return true;        // GR2
        return TryGet(directiveName, out var info) && info.Level == 2
            && UnderLevel2(level3, directiveName);                                               // GR3
    }

    /// <summary>All catalogued LEVEL-3 names (the >>TURN GR2/GR3 expansion universe). The open EC-USER-*
    /// family is not enumerable: TURN matching treats EC-ALL / a level-2 event as covering them by the
    /// hierarchy predicate instead of by expansion (same observable behavior, ISO §2023:7.3.25.4 GR2/GR3).</summary>
    public static IEnumerable<EcInfo> Level3Rows => Table.Values.Where(i => i.Level == 3);

    /// <summary>The EC-I-O level-3 exception-name for an I-O status value (ISO §2023:9.1.13.1): first digit 1→at-end,
    /// 2→invalid-key, 3→PERMANENT-ERROR, 4→LOGIC-ERROR, 5→RECORD-OPERATION, 6→file-sharing, 7→RECORD-CONTENT,
    /// 9→IMP; '0x' with x≠'0' → EC-I-O-WARNING; '00' (clean success) → null (no exception condition).
    /// <para>This is the default correspondence, not the only answer. It is the map §2023:9.1.13.1 prints, and it
    /// covers every condition the standard reaches THROUGH a status. A rule that names its condition instead,
    /// §2023:13.18.34.4 GR6b 2's EC-I-O-LINAGE is the one such EC-I-O rule, wins over it for that operation
    /// (§2023:14.6.13.1.1: <i>"Unless otherwise specified, if more than one exception is detected during the execution
    /// of a statement, the one that is set to exist is undefined"</i>, the specific rule is the "otherwise
    /// specified"). The connector carries the named one on <c>FileConnector.IoConditionName</c> and
    /// <c>CobolFile.IoConditionName</c> is the one place the two are combined; never call this directly from a
    /// generated hook.</para></summary>
    /// <param name="status">The two characters of the I-O status.</param>
    public static string? IoEcOfStatus(string status)
    {
        if (status.Length < 2) return null;
        return status[0] switch
        {
            '0' => status[1] == '0' ? null : "EC-I-O-WARNING",
            '1' => "EC-I-O-AT-END",
            '2' => "EC-I-O-INVALID-KEY",
            '3' => "EC-I-O-PERMANENT-ERROR",
            '4' => "EC-I-O-LOGIC-ERROR",
            '5' => "EC-I-O-RECORD-OPERATION",
            '6' => "EC-I-O-FILE-SHARING",
            '7' => "EC-I-O-RECORD-CONTENT",
            '9' => "EC-I-O-IMP",
            _ => null,
        };
    }

    /// <summary>True when the I-O status value indicates a fatal EC-I-O exception condition (ISO §2023:9.1.13.1:
    /// "any that begin with the digit 3, 4, or 7, and any that begin with the digit 9 that the implementor
    /// defines as fatal"). Every 9x the runtime produces itself ('90', '91') is fatal, the loud-failure doctrine; the 9x
    /// values a COBOL-85 program is told for a condition 1985 does not list, and a COBOL-2002 or COBOL-2014 program for a
    /// condition only 2023 lists, are fatal exactly when that condition is (§1985:VII.1.3.5's "any that
    /// begin with the digit 9 that the implementor defines as critical"; <c>IO.IoStatus1985.IsCritical</c>),
    /// so a '5x' or '6x' reported as '93' to '98' stays continuable.</summary>
    /// <param name="status">The two characters of the I-O status.</param>
    [GeneratedCodeCallable]
    public static bool IsFatalIoStatus(string status) =>
        status.Length > 0 && (status[0] is '3' or '4' or '7' || status[0] == '9' && IO.IoStatus1985.IsCritical(status));

    /// <summary>The EC-I-O level-3 names a file connector can set to exist, in the canonical mask-bit order: the
    /// compiler's per-statement enable mask (bit i = name i) and the generated <c>__IoCheckEc</c> consult this
    /// one order; never re-derive it elsewhere. Order is append-only: the mask is a
    /// compile-time integer baked into the generated call and decoded at run time, so a reordering would make a
    /// compiled program's enabled names mean a different set.
    /// <para>The first nine are §2023:9.1.13.1's status-derived names (first digit → name). <c>EC-I-O-LINAGE</c> is
    /// not one of them (no I-O status value corresponds to it; §2023:13.18.34.4 GR6b 2 names it directly) and it
    /// is in the mask for the same reason the others are: a program enables checking for it by name, per file,
    /// through <c>&gt;&gt;TURN</c>. <c>EC-I-O-EOP</c> and <c>EC-I-O-EOP-OVERFLOW</c> (§2023:14.9.51.4 GR27a) are the
    /// same shape; an EC-I-O name missing here is catalogued and never raisable, so a program enabling it
    /// would get a zero mask bit and its declarative would never run. <c>TurnStateTests</c> asserts that every level-3
    /// EC-I-O row of the catalog has a bit here, so a name cannot be catalogued without one.</para></summary>
    public static readonly string[] IoMaskNames =
    [
        "EC-I-O-AT-END", "EC-I-O-INVALID-KEY", "EC-I-O-PERMANENT-ERROR", "EC-I-O-LOGIC-ERROR",
        "EC-I-O-RECORD-OPERATION", "EC-I-O-FILE-SHARING", "EC-I-O-RECORD-CONTENT", "EC-I-O-IMP", "EC-I-O-WARNING",
        IoLinage, IoEop, IoEopOverflow,
    ];

    /// <summary>The conditions outside EC-I-O that an input-output statement sets to exist by itself: the ones the use of a
    /// key's locale-based collating sequence sets (§2023:8.2.1's EC-LOCALE-MISSING at the OPEN; §2023:8.8.4.2.11's
    /// EC-LOCALE-INCOMPATIBLE at a comparison of keys). The connector reports each like a rule-named EC-I-O condition, an
    /// unsuccessful I-O status with the name beside it, so <c>__IoCheckEc</c> needs a mask bit for it, in a range of
    /// its own (append-only, as <see cref="IoMaskNames"/> is). Declared for a statement only when its file has a
    /// locale-based key sequence (<c>StatementRaiseDeclarations.KeySequenceRaise</c>).</summary>
    public static readonly string[] KeySequenceMaskNames = ["EC-LOCALE-MISSING", "EC-LOCALE-INCOMPATIBLE"];

    /// <summary>Is <paramref name="ecName"/> one of <see cref="KeySequenceMaskNames"/>?</summary>
    internal static bool IsKeySequenceName(string ecName) => KeySequenceMaskNames.Any(n => CobolNames.Same(n, ecName));

    /// <summary>The first mask bit of <see cref="KeySequenceMaskNames"/>, above the ones <see cref="IoMaskNames"/> appends into.</summary>
    private const int KeySequenceMaskBase = 24;

    /// <summary>The mask bit of a name a file connector can report (<see cref="IoMaskNames"/> or
    /// <see cref="KeySequenceMaskNames"/>); 0 for any other.</summary>
    /// <param name="ecName">The exception-name.</param>
    [GeneratedCodeCallable]
    public static int IoBit(string ecName)
    {
        for (int i = 0; i < IoMaskNames.Length; i++)
            if (CobolNames.Same(IoMaskNames[i], ecName)) return 1 << i;
        for (int i = 0; i < KeySequenceMaskNames.Length; i++)
            if (CobolNames.Same(KeySequenceMaskNames[i], ecName)) return 1 << (KeySequenceMaskBase + i);
        return 0;
    }
}
