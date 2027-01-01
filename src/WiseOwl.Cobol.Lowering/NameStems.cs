// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// Every stem of the names the lowering numbers, with the sequence each draws from. A stem is declared once, here, and no two
/// stems can spell one name (<see cref="All"/>; the unit test <c>NameStemsTests</c> holds every pair to it): two stems of one spelling numbered by two sequences could meet at one
/// number in one function, which C# refuses (CS0128, CS0136) and checker rule B22 refuses under every back end. The bound tree's numbered locals (<c>LocalNames</c>) are
/// stems here too, so a stem the lowering numbers cannot spell one of theirs.
/// </summary>
internal static class NameStems
{
    /// <summary>How long a sequence's numbering lasts; null for <see cref="NameSequence.Bound"/>, which no allocator numbers.</summary>
    public static NameLifetime? LifetimeOf(NameSequence sequence) => sequence switch
    {
        NameSequence.Bound => null,
        NameSequence.IntrinsicArguments or NameSequence.OdoSearch => NameLifetime.Unit,
        _ => NameLifetime.RunUnit,
    };

    // ── GO TO … DEPENDING ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem DependingSelector = new("__dep", NameSequence.Depending);

    // ── debugging declaratives ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem DebugPhrase = new("__dbgPhrase", NameSequence.DebugPhrases, Indices: 1);
    public static readonly NameStem DebugStored = new("__dbgStored", NameSequence.DebugPhrases);
    public static readonly NameStem DebugStoredOk = new("__dbgStored", NameSequence.DebugPhrases, Suffix: "Ok");

    // ── ON SIZE ERROR ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem SizeErrorFlag = new("__sizeErr", NameSequence.SizeError);

    // ── store temporaries and senders evaluated once ─────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem BothOperandsImage = new("__be", NameSequence.StoreTemporary);
    public static readonly NameStem IntermediateEntry = new("__ie", NameSequence.StoreTemporary);
    public static readonly NameStem Quotient = new("__q", NameSequence.StoreTemporary);
    public static readonly NameStem RemainderQuotient = new("__sq", NameSequence.StoreTemporary);
    public static readonly NameStem StoredValue = new("__sv", NameSequence.StoreTemporary);
    public static readonly NameStem SenderHeld = new("__sg", NameSequence.StoreTemporary);
    public static readonly NameStem HeldOperand = new("__op", NameSequence.StoreTemporary);
    public static readonly NameStem HeldValue = new("__held", NameSequence.StoreTemporary);
    public static readonly NameStem NewFactory = new("__nf", NameSequence.StoreTemporary);
    public static readonly NameStem ReceiverBracket = new("__rb", NameSequence.StoreTemporary);
    public static readonly NameStem UniversalArguments = new("__ua", NameSequence.StoreTemporary);
    public static readonly NameStem UniversalReturned = new("__ur", NameSequence.StoreTemporary);
    public static readonly NameStem UniversalMethodName = new("__um", NameSequence.StoreTemporary);
    public static readonly NameStem SetObjectReferenceOnce = new("__setOr", NameSequence.StoreTemporary);
    public static readonly NameStem SetPointerOnce = new("__setPtr", NameSequence.StoreTemporary);
    public static readonly NameStem SetProgramPointerOnce = new("__setPp", NameSequence.StoreTemporary);
    public static readonly NameStem SetFunctionPointerOnce = new("__setFp", NameSequence.StoreTemporary);
    /// <summary>identifier-1 of an INITIALIZE, located where no store of the expansion is sure to locate it.</summary>
    public static readonly NameStem InitializeReceiver = new("__iniItem", NameSequence.StoreTemporary);

    // ── READ ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem ReadImage = new("__rd", NameSequence.ReadImage);
    public static readonly NameStem ReadVerdict = new("__rok", NameSequence.ReadImage);

    // ── the exception machinery ──────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem RaiseResult = new("__r", NameSequence.Exception);
    public static readonly NameStem ActivationResume = new("__as", NameSequence.Exception);
    public static readonly NameStem ArgumentsBegun = new("__arg", NameSequence.Exception);
    public static readonly NameStem NonfatalResume = new("__nr", NameSequence.Exception);
    public static readonly NameStem StatusBefore = new("__ios", NameSequence.Exception);
    public static readonly NameStem EnteredStatement = new("__ecs", NameSequence.Exception);
    public static readonly NameStem ActivationFatal = new("__af", NameSequence.Exception);
    public static readonly NameStem SavedChecking = new("__ck", NameSequence.Exception);
    public static readonly NameStem CheckingEngine = new("__cke", NameSequence.Exception);
    public static readonly NameStem SizeErrorCaught = new("__cse", NameSequence.Exception);
    public static readonly NameStem DebugWasStored = new("__dbgWas", NameSequence.Exception);
    public static readonly NameStem SizeErrorIdentifying = new("__sizeId", NameSequence.Exception);
    public static readonly NameStem SizeErrorCondition = new("__sizeEc", NameSequence.Exception);
    public static readonly NameStem CallProgramException = new("__cp", NameSequence.Exception);
    public static readonly NameStem CallException = new("__ce", NameSequence.Exception);
    public static readonly NameStem ActivationTermination = new("__gr17", NameSequence.Exception);
    public static readonly NameStem PropagatedRaised = new("__praised", NameSequence.Exception);
    public static readonly NameStem PropagatedObject = new("__po", NameSequence.Exception);
    public static readonly NameStem ObjectDispatchResult = new("__or", NameSequence.Exception);
    public static readonly NameStem PropagatedName = new("__pn", NameSequence.Exception);
    public static readonly NameStem PropagatedFatal = new("__pf", NameSequence.Exception);
    public static readonly NameStem CommunicationReceipt = new("__receipt", NameSequence.Exception);
    public static readonly NameStem ResumePerform = new("__rp", NameSequence.Exception);
    public static readonly NameStem CorrespondingIncompatible = new("__corrInc", NameSequence.Exception);
    public static readonly NameStem MessageOutcome = new("__msg", NameSequence.Exception);
    /// <summary>The outcome of a screen statement's engine call.</summary>
    public static readonly NameStem ScreenOutcome = new("__scr", NameSequence.Exception);
    public static readonly NameStem PositionedScreen = new("__scrAt", NameSequence.Exception);
    public static readonly NameStem ReportActive = new("__rptAct", NameSequence.Exception);
    public static readonly NameStem ReportImage = new("__rimg", NameSequence.Exception);
    public static readonly NameStem IoResult = new("__ior", NameSequence.Exception);
    public static readonly NameStem IoRan = new("__ran", NameSequence.Exception);
    public static readonly NameStem IoItem8 = new("__item8_", NameSequence.Exception);
    /// <summary>The EC-I-O names in force for an input-output statement whose checking turns on the file's open mode, and those of them with LOCATION.</summary>
    public static readonly NameStem IoChecked = new("__chk", NameSequence.Exception);
    public static readonly NameStem IoLocated = new("__chl", NameSequence.Exception);
    public static readonly NameStem TransactionRefused = new("__refused", NameSequence.Exception);
    public static readonly NameStem ValidateIndicator = new("__vi", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateTarget = new("__vt", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateStillValid = new("__vs", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateStillValidCursor = new("__vc", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateCount = new("__vn", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateCountCursor = new("__vnc", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidatePresence = new("__vp", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidatePresenceCursor = new("__vpc", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateEnd = new("__vend", NameSequence.Exception);
    public static readonly NameStem ValidateRecord = new("__vr", NameSequence.Exception);
    public static readonly NameStem ValidateRecordLength = new("__vrl", NameSequence.Exception);
    /// <summary>Stage five's kinds of invalidity. Not <c>__vk</c>, the VARYING counter's stem (<see cref="ValidateVaryingCounter"/>): one VALIDATE declares both, and the two
    /// numberings could meet (CS0136).</summary>
    public static readonly NameStem ValidateKinds = new("__vkd", NameSequence.Exception);
    public static readonly NameStem ValidateSelected = new("__vx", NameSequence.Exception);
    public static readonly NameStem ValidateStatusDone = new("__vsd", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateStatusReferenced = new("__vsr", NameSequence.Exception, Indices: 1);
    public static readonly NameStem ValidateStatusState = new("__vss", NameSequence.Exception, Indices: 1);

    // ── PERFORM ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem SegmentIteration = new("__segIter", NameSequence.Loop);
    public static readonly NameStem PerformContinue = new("__pcont", NameSequence.Loop);
    public static readonly NameStem PerformExit = new("__pexit", NameSequence.Loop);
    public static readonly NameStem PerformEnd = new("__pend", NameSequence.Loop);
    public static readonly NameStem DebugTriggerHeld = new("__dbgt", NameSequence.Loop);
    public static readonly NameStem TimesCount = new("__n", NameSequence.Loop);
    public static readonly NameStem TimesCounter = new("__i", NameSequence.Loop);

    // ── SET amounts ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem SetRawAmount = new("__amt", NameSequence.SetAmount);
    public static readonly NameStem SetLandedIndex = new("__set", NameSequence.SetAmount);
    public static readonly NameStem SetLandedCapacity = new("__cap", NameSequence.SetAmount);
    public static readonly NameStem VaryingLandedFrom = new("__pv", NameSequence.SetAmount);
    public static readonly NameStem SetSizeNotAvailable = new("__size", NameSequence.SetAmount);

    // ── SEARCH ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem SearchTable = new("__searchTbl", NameSequence.Search);
    public static readonly NameStem SearchAtEnd = new("__searchAtEnd", NameSequence.Search);
    public static readonly NameStem SearchEnd = new("__searchEnd", NameSequence.Search);
    public static readonly NameStem SearchProbe = new("__search", NameSequence.Search);
    /// <summary>The bounds of the occurrences a SEARCH ALL has yet to exclude.</summary>
    public static readonly NameStem SearchLow = new("__searchLow", NameSequence.Search);
    public static readonly NameStem SearchHigh = new("__searchHigh", NameSequence.Search);
    public static readonly NameStem SearchCondition = new("__searchEc", NameSequence.Search);

    // ── CALL ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem CallError = new("__callErr", NameSequence.Call);
    public static readonly NameStem CallSucceeded = new("__callOk", NameSequence.Call);
    /// <summary>The name of one program a CANCEL statement names by an identifier, taken before the statement cancels any.</summary>
    public static readonly NameStem CancelledName = new("__cancel", NameSequence.Call);
    /// <summary>One activation's question how much of its result is in use (<c>ResultLength</c>): a CALL's, a function's and an INVOKE's.</summary>
    public static readonly NameStem ResultLength = new("__rlen", NameSequence.Call);

    // ── INSPECT ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem InspectImage = new("__ins", NameSequence.Inspect);
    public static readonly NameStem InspectOperand = new("__insOp", NameSequence.Inspect, Indices: 1);
    public static readonly NameStem InspectCounts = new("__cnt", NameSequence.Inspect);
    /// <summary>The part of identifier-1 the statement changed, and the position it starts at.</summary>
    public static readonly NameStem InspectChanged = new("__insNew", NameSequence.Inspect);
    public static readonly NameStem InspectChangedAt = new("__insAt", NameSequence.Inspect);

    // ── keyed and record I-O ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem KeyedStatus = new("__kst", NameSequence.Keyed);
    public static readonly NameStem KeyedImage = new("__kim", NameSequence.Keyed);
    public static readonly NameStem ReadFramed = new("__dyn", NameSequence.Keyed);
    public static readonly NameStem ReleasedRecord = new("__rel", NameSequence.Keyed);
    public static readonly NameStem WriteStatus = new("__wst", NameSequence.Keyed);
    public static readonly NameStem RewriteStatus = new("__rwst", NameSequence.Keyed);

    // ── INVOKE ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem InvokeArgument = new("__iv", NameSequence.Invoke, Indices: 1);
    public static readonly NameStem InvokeResult = new("__ivr", NameSequence.Invoke);
    public static readonly NameStem InvokeInvocation = new("__ivn", NameSequence.Invoke);

    // ── pointers ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem PointerAmount = new("__ptrBy", NameSequence.Pointer);
    public static readonly NameStem NotAvailable = new("__notAvail", NameSequence.Pointer);
    public static readonly NameStem NotAllocated = new("__notAlloc", NameSequence.Pointer);
    public static readonly NameStem ProgramPointerName = new("__ppNm", NameSequence.Pointer);
    public static readonly NameStem ProgramPointerNotFound = new("__ppNf", NameSequence.Pointer);
    public static readonly NameStem ProgramPointerEntry = new("__ppE", NameSequence.Pointer);
    public static readonly NameStem FunctionPointerName = new("__fpNm", NameSequence.Pointer);
    public static readonly NameStem FunctionPointerNotFound = new("__fpNf", NameSequence.Pointer);
    public static readonly NameStem FunctionPointerAddress = new("__fpA", NameSequence.Pointer);
    public static readonly NameStem FunctionPointerBad = new("__fpBad", NameSequence.Pointer);

    // ── SORT and MERGE ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem SortTermination = new("__srtEnd", NameSequence.Sort);
    public static readonly NameStem SortRecord = new("__srt", NameSequence.Sort);
    public static readonly NameStem SortInputEnd = new("__srtIn", NameSequence.Sort);
    public static readonly NameStem SortBypass = new("__srtBy", NameSequence.Sort);
    public static readonly NameStem SortRecordNumber = new("__srn", NameSequence.Sort);
    public static readonly NameStem SortOutputEnd = new("__srtOut", NameSequence.Sort);
    public static readonly NameStem SortWorkRecord = new("__srw", NameSequence.Sort);
    public static readonly NameStem SortUsed = new("__sru", NameSequence.Sort);
    public static readonly NameStem TableArray = new("__ta", NameSequence.Sort);
    public static readonly NameStem TableOccurrences = new("__oc", NameSequence.Sort);
    public static readonly NameStem TableOrder = new("__ix", NameSequence.Sort);
    /// <summary>The elements copied out before they are placed back. Not <c>__cp</c>, a CALL's caught exception (<see cref="CallProgramException"/>): a table SORT and a CALL of
    /// one paragraph could meet at one number (CS0136).</summary>
    public static readonly NameStem TableCopy = new("__tcp", NameSequence.Sort);
    public static readonly NameStem TableComparer = new("__tc", NameSequence.Sort);
    /// <summary>The count of a shared area's current occurrences. Not <c>__n</c>, a PERFORM TIMES count (<see cref="TimesCount"/>): a table SORT and a PERFORM of one
    /// paragraph could meet at one number (CS0128).</summary>
    public static readonly NameStem TableCount = new("__tn", NameSequence.Sort);
    public static readonly NameStem TableImages = new("__im", NameSequence.Sort);
    public static readonly NameStem TableSlotOccurrence = new("__q", NameSequence.Sort, Indices: 2);
    public static readonly NameStem TableSlot = new("__sl", NameSequence.Sort, Indices: 1);
    public static readonly NameStem TableElement = new("__e", NameSequence.Sort);
    public static readonly NameStem TableWeights = new("__sw", NameSequence.Sort);
    public static readonly NameStem TableNationalWeights = new("__swn", NameSequence.Sort);

    // ── STRING and UNSTRING ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem StringPointer = new("__strPtr", NameSequence.StringUnstring);
    public static readonly NameStem StringPointerAtStart = new("__strPtr0", NameSequence.StringUnstring);
    public static readonly NameStem StringOverflow = new("__strOvf", NameSequence.StringUnstring);
    public static readonly NameStem StringInto = new("__strInto", NameSequence.StringUnstring);
    public static readonly NameStem StringSending = new("__strSrc", NameSequence.StringUnstring, Indices: 1);
    public static readonly NameStem StringDelimiter = new("__strDlm", NameSequence.StringUnstring, Indices: 1);
    public static readonly NameStem StringOld = new("__strOld", NameSequence.StringUnstring);
    public static readonly NameStem UnstringSending = new("__unsSrc", NameSequence.StringUnstring);
    public static readonly NameStem UnstringDelimiters = new("__unsDel", NameSequence.StringUnstring);
    public static readonly NameStem UnstringAll = new("__unsAll", NameSequence.StringUnstring);
    public static readonly NameStem UnstringPointer = new("__unsPtr", NameSequence.StringUnstring);
    public static readonly NameStem UnstringPointerAtStart = new("__unsPtr", NameSequence.StringUnstring, Suffix: "__0");
    public static readonly NameStem UnstringTally = new("__unsTly", NameSequence.StringUnstring);
    public static readonly NameStem UnstringOverflow = new("__unsOvf", NameSequence.StringUnstring);
    public static readonly NameStem UnstringCount = new("__unsCnt", NameSequence.StringUnstring, Indices: 1);
    public static readonly NameStem UnstringField = new("__unsFld", NameSequence.StringUnstring, Indices: 1);
    public static readonly NameStem UnstringDelimiter = new("__unsDlm", NameSequence.StringUnstring, Indices: 1);
    public static readonly NameStem UnstringDelimiterIndex = new("__unsDi", NameSequence.StringUnstring, Indices: 1);

    // ── numbered in each unit ────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem TableAllArguments = new("__xs", NameSequence.IntrinsicArguments);
    public static readonly NameStem OdoFound = new("__odoFound", NameSequence.OdoSearch);

    // ── numbered by the bound tree ───────────────────────────────────────────────────────────────────────────────────────────────────────────
    public static readonly NameStem InitializeOccurrence = new("__ini", NameSequence.Bound);
    public static readonly NameStem ValidateOccurrence = new("__val", NameSequence.Bound);
    public static readonly NameStem ElementMoveOccurrence = new("__vlm", NameSequence.Bound);
    public static readonly NameStem TableComparisonOccurrence = new("__tcmp", NameSequence.Bound);
    public static readonly NameStem CorrespondingSendingAnchor = new("__corr", NameSequence.Bound, Suffix: "s");
    public static readonly NameStem CorrespondingReceivingAnchor = new("__corr", NameSequence.Bound, Suffix: "t");
    public static readonly NameStem TableAllIndices = new("__all", NameSequence.Bound);
    public static readonly NameStem HeldTableAllIndices = new("__hold", NameSequence.Bound);
    public static readonly NameStem WholeTableIndices = new("__whole", NameSequence.Bound);
    public static readonly NameStem ReportVaryingCounter = new("__kv", NameSequence.Bound);
    public static readonly NameStem ValidateVaryingCounter = new("__vk", NameSequence.Bound);
    /// <summary>Not the program arm's <c>__lnk</c> member stem: that carrier is a class member the binder names.</summary>
    public static readonly NameStem MethodFormalCarrier = new("__mlnk", NameSequence.Bound);
    public static readonly NameStem IdentifiedOperand = new("__idn", NameSequence.Bound);
    public static readonly NameStem HandledBefore = new("__hnb", NameSequence.Exception);
    public static readonly NameStem HandlerExitSignal = new("__eps", NameSequence.Exception);
    public static readonly NameStem ExceptionPerformFinally = new("__f3fin", NameSequence.Bound);
    public static readonly NameStem ExceptionPerformEnd = new("__f3end", NameSequence.Bound);

    /// <summary>Every stem, by reflection over this class's fields.</summary>
    public static IReadOnlyList<(string Field, NameStem Stem)> All { get; } =
        [.. typeof(NameStems).GetFields(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static)
            .Where(f => f.FieldType == typeof(NameStem)).Select(f => (f.Name, (NameStem)f.GetValue(null)!))];
}
