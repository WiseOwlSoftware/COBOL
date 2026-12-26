// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The gate of every grammar fragment that has no gate of its own yet.</summary>
internal sealed class RemainingConstructGate(ConformanceWalk walk, ReservedWordSet reservedWords, CobolWordsMap cobolWords, ClientWrittenTokens clientWritten, DebuggingModeUnits debuggingModes) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.LabelRecordsClauseContext>(CheckLabelRecordsClause);
        map.On<CobolParserCore.ValueOfClauseContext>(CheckValueOfClause);
        map.On<CobolParserCore.DataRecordsClauseContext>(CheckDataRecordsClause);
        map.On<CobolParserCore.RecordClauseContext>(CheckRecordClause);
        map.On<CobolParserCore.MultipleFileClauseContext>(CheckMultipleFileClause);
        map.On<CobolParserCore.ApplyCommitClauseContext>(CheckApplyCommitClause);
        map.On<CobolParserCore.PaddingCharacterClauseContext>(CheckPaddingCharacterClause);
        map.On<CobolParserCore.MemorySizeClauseContext>(CheckMemorySizeClause);
        map.On<CobolParserCore.SegmentLimitClauseContext>(CheckSegmentLimitClause);
        map.On<CobolParserCore.DebuggingModeClauseContext>(CheckDebuggingModeClause);
        map.On<CobolParserCore.AuthorParagraphContext>(CheckAuthorParagraph);
        map.On<CobolParserCore.InstallationParagraphContext>(CheckInstallationParagraph);
        map.On<CobolParserCore.DateWrittenParagraphContext>(CheckDateWrittenParagraph);
        map.On<CobolParserCore.DateCompiledParagraphContext>(CheckDateCompiledParagraph);
        map.On<CobolParserCore.SecurityParagraphContext>(CheckSecurityParagraph);
        map.On<CobolParserCore.RemarksParagraphContext>(CheckRemarksParagraph);
        map.On<CobolParserCore.StopStatementContext>(CheckStopStatement);
        map.On<CobolParserCore.UsageClauseContext>(CheckUsageClause);
        map.On<CobolParserCore.ContinueStatementContext>(CheckContinueStatement);
        map.On<CobolParserCore.WriteBeforeAfterContext>(CheckWriteBeforeAfter);
        map.On<CobolParserCore.PerformUntilTargetContext>(CheckPerformUntilTarget);
        map.On<CobolParserCore.PerformVaryingContext>(CheckPerformVarying);
        map.On<CobolParserCore.PerformVaryingAfterContext>(CheckPerformVaryingAfter);
        map.On<CobolParserCore.ProcedureDivisionContext>(CheckProcedureDivision);
        map.On<CobolParserCore.ConditionalPhrasesContext>(CheckConditionalPhrases);
        map.On<CobolParserCore.GlobalClauseContext>(CheckGlobalClause);
        map.On<CobolParserCore.InspectConvertingPhraseContext>(CheckInspectConvertingPhrase);
        map.On<CobolParserCore.RelativeKeyClauseContext>(CheckRelativeKeyClause);
        map.On<CobolParserCore.SubscriptPartContext>(CheckSubscriptPart);
        map.On<CobolParserCore.UnstringStatementContext>(CheckUnstringStatement);
        map.On<CobolParserCore.FunctionCallContext>(CheckFunctionCall);
        map.On<CobolParserCore.SearchStatementContext>(CheckSearchStatement);
        map.On<CobolParserCore.SearchAllStatementContext>(CheckSearchAllStatement);
        map.On<CobolParserCore.PerformStatementContext>(CheckPerformStatement);
        map.On<CobolParserCore.OpenFileSpecContext>(CheckOpenFileSpec);
        map.On<CobolParserCore.CloseOptionContext>(CheckCloseOption);
        map.On<CobolParserCore.ExitStatementContext>(CheckExitStatement);
        map.On<CobolParserCore.IfStatementContext>(CheckIfStatement);
        map.On<CobolParserCore.NextSentenceStatementContext>(CheckNextSentenceStatement);
        map.On<CobolParserCore.RerunClauseContext>(CheckRerunClause);
        map.On<CobolParserCore.UseStatementContext>(CheckUseStatement);
        map.On<CobolParserCore.SectionDefinitionContext>(CheckSectionDefinition);
        map.On<CobolParserCore.DeclarativeSectionContext>(CheckDeclarativeSection);
        map.On<CobolParserCore.BasedClauseContext>(CheckBasedClause);
        map.On<CobolParserCore.AlignedClauseContext>(CheckAlignedClause);
        map.On<CobolParserCore.GroupUsageClauseContext>(CheckGroupUsageClause);
        map.On<CobolParserCore.AnyLengthClauseContext>(CheckAnyLengthClause);
        map.On<CobolParserCore.DynamicLengthClauseContext>(CheckDynamicLengthClause);
        map.On<CobolParserCore.PictureClauseContext>(CheckPictureClause);
        map.On<CobolParserCore.ValueClauseContext>(CheckValueClause);
        map.On<CobolParserCore.ValueClauseFalsePhraseContext>(CheckValueClauseFalsePhrase);
        map.On<CobolParserCore.SetBooleanStatementContext>(CheckSetBooleanStatement);
        map.On<CobolParserCore.TypeClauseContext>(CheckTypeClause);
        map.On<CobolParserCore.PropertyClauseContext>(CheckPropertyClause);
        map.On<CobolParserCore.ConstantEntryBodyContext>(CheckConstantEntryBody);
        map.On<CobolParserCore.ConstantRecordClauseContext>(CheckConstantRecordClause);
        map.On<CobolParserCore.SameAsClauseContext>(CheckSameAsClause);
        map.On<CobolParserCore.TypedefClauseContext>(CheckTypedefClause);
        map.On<CobolParserCore.ExternalClauseContext>(CheckExternalClause);
        map.On<CobolParserCore.DataDescriptionEntryContext>(CheckDataDescriptionEntry);
        map.On<CobolParserCore.ReportPresentWhenClauseContext>(CheckReportPresentWhenClause);
        map.On<CobolParserCore.ReportVaryingClauseContext>(CheckReportVaryingClause);
        map.On<CobolParserCore.ReportColumnClauseContext>(CheckReportColumnClause);
        map.On<CobolParserCore.ReportSourceClauseContext>(CheckReportSourceClause);
        map.On<CobolParserCore.ReportGroupEntryContext>(CheckReportGroupEntry);
        map.On<CobolParserCore.ReportGroupTypeContext>(CheckReportGroupType);
        map.On<CobolParserCore.ReportControlNameContext>(CheckReportControlName);
        map.On<CobolParserCore.ReportControlClauseContext>(CheckReportControlClause);
        map.On<CobolParserCore.ReportSumResetContext>(CheckReportSumReset);
        map.On<CobolParserCore.ReportRelativeSignContext>(CheckReportRelativeSign);
        map.On<CobolParserCore.ReportLineClauseContext>(CheckReportLineClause);
        map.On<CobolParserCore.ReportLineOperandContext>(CheckReportLineOperand);
        map.On<CobolParserCore.ReportNextGroupClauseContext>(CheckReportNextGroupClause);
        map.On<CobolParserCore.ReportSumClauseContext>(CheckReportSumClause);
        map.On<CobolParserCore.ReportSumGroupContext>(CheckReportSumGroup);
        map.On<CobolParserCore.ReportCodeClauseContext>(CheckReportCodeClause);
        map.On<CobolParserCore.ReportPageClauseContext>(CheckReportPageClause);
        map.On<CobolParserCore.ReportPageSubclauseContext>(CheckReportPageSubclause);
        map.On<CobolParserCore.ClassDefinitionContext>(CheckClassDefinition);
        map.On<CobolParserCore.InterfaceDefinitionContext>(CheckInterfaceDefinition);
        map.On<CobolParserCore.OccursClauseContext>(CheckOccursClause);
        map.On<CobolParserCore.SharingClauseContext>(CheckSharingClause);
        map.On<CobolParserCore.LockModeClauseContext>(CheckLockModeClause);
        map.On<CobolParserCore.FileCollatingSequenceClauseContext>(CheckFileCollatingSequenceClause);
        map.On<CobolParserCore.AssignClauseContext>(CheckAssignClause);
        map.On<CobolParserCore.OrganizationClauseContext>(CheckOrganizationClause);
        map.On<CobolParserCore.AlternateKeySuppressWhenContext>(CheckAlternateKeySuppressWhen);
        map.On<CobolParserCore.RecordKeySourcePhraseContext>(CheckRecordKeySourcePhrase);
        map.On<CobolParserCore.AlphabetClauseContext>(CheckAlphabetClause);
        map.On<CobolParserCore.DynamicLengthStructureClauseContext>(CheckDynamicLengthStructureClause);
        map.On<CobolParserCore.OrderTableClauseContext>(CheckOrderTableClause);
        map.On<CobolParserCore.CharacterClassificationClauseContext>(CheckCharacterClassificationClause);
        map.On<CobolParserCore.LocaleClauseContext>(CheckLocaleClause);
        map.On<CobolParserCore.SetLocaleStatementContext>(CheckSetLocaleStatement);
        map.On<CobolParserCore.ProgramCollatingSequenceClauseContext>(CheckProgramCollatingSequenceClause);
        map.On<CobolParserCore.IdentificationDivisionContext>(CheckIdentificationDivision);
        map.On<CobolParserCore.InputOutputSectionContext>(CheckInputOutputSection);
        map.On<CobolParserCore.RepositoryParagraphContext>(CheckRepositoryParagraph);
        map.On<CobolParserCore.ObjectComputerParagraphContext>(CheckObjectComputerParagraph);
        map.On<CobolParserCore.SourceComputerParagraphContext>(CheckSourceComputerParagraph);
        map.On<CobolParserCore.ClassDefinitionClauseContext>(CheckClassDefinitionClause);
        map.On<CobolParserCore.SymbolicCharactersClauseContext>(CheckSymbolicCharactersClause);
        map.On<CobolParserCore.FormatClauseContext>(CheckFormatClause);
        map.On<CobolParserCore.SelectWhenClauseContext>(CheckSelectWhenClause);
        map.On<CobolParserCore.CodeSetClauseContext>(CheckCodeSetClause);
        map.On<CobolParserCore.ReturningClauseContext>(CheckReturningClause);
        map.On<CobolParserCore.RaisingClauseContext>(CheckRaisingClause);
        map.On<CobolParserCore.UsingByValueContext>(CheckUsingByValue);
        map.On<CobolParserCore.LocalStorageSectionContext>(CheckLocalStorageSection);
        map.On<CobolParserCore.ScreenSectionContext>(CheckScreenSection);
        map.On<CobolParserCore.RepositoryEntryContext>(CheckRepositoryEntry);
        map.On<CobolParserCore.UnlockStatementContext>(CheckUnlockStatement);
        map.On<CobolParserCore.FreeStatementContext>(CheckFreeStatement);
        map.On<CobolParserCore.AlterStatementContext>(CheckAlterStatement);
        map.On<CobolParserCore.EnterStatementContext>(CheckEnterStatement);
        map.On<CobolParserCore.DeleteFileStatementContext>(CheckDeleteFileStatement);
        map.On<CobolParserCore.SetToStatementContext>(CheckSetToStatement);
        map.On<CobolParserCore.AddressIdentifierContext>(CheckAddressIdentifier);
        map.On<CobolParserCore.AllocateStatementContext>(CheckAllocateStatement);
        map.On<CobolParserCore.OpenStatementContext>(CheckOpenStatement);
        map.On<CobolParserCore.GobackStatementContext>(CheckGobackStatement);
        map.On<CobolParserCore.CallStatementContext>(CheckCallStatement);
        map.On<CobolParserCore.DisplayStatementContext>(CheckDisplayStatement);
        map.On<CobolParserCore.AcceptStatementContext>(CheckAcceptStatement);
        map.On<CobolParserCore.InspectStatementContext>(CheckInspectStatement);
        map.On<CobolParserCore.InitializeStatementContext>(CheckInitializeStatement);
        map.On<CobolParserCore.InitializeCategoryNameContext>(CheckInitializeCategoryName);
        map.On<CobolParserCore.InitializeReplacingItemContext>(CheckInitializeReplacingItem);
        map.On<CobolParserCore.RewriteStatementContext>(CheckRewriteStatement);
        map.On<CobolParserCore.WriteStatementContext>(CheckWriteStatement);
        map.On<CobolParserCore.RecordFromPhraseContext>(CheckRecordFromPhrase);
        map.On<CobolParserCore.SortStatementContext>(CheckSortStatement);
        map.On<CobolParserCore.SortCollatingPhraseContext>(CheckSortCollatingPhrase);
        map.On<CobolParserCore.RaiseStatementContext>(CheckRaiseStatement);
        map.On<CobolParserCore.ResumeStatementContext>(CheckResumeStatement);
        map.On<CobolParserCore.SetLastExceptionStatementContext>(CheckSetLastExceptionStatement);
        map.On<CobolParserCore.SetContentStatementContext>(CheckSetContentStatement);
        map.On<CobolParserCore.RaisingPhraseContext>(CheckRaisingPhrase);
        map.On<CobolParserCore.ExternalizedNamePhraseContext>(CheckExternalizedNamePhrase);
        map.On<CobolParserCore.FunctionIdParagraphContext>(CheckFunctionIdParagraph);
        map.On<CobolParserCore.PrototypePhraseContext>(CheckPrototypePhrase);
        map.On<CobolParserCore.ProgramIdAttributesContext>(CheckProgramIdAttributes);
        map.On<CobolParserCore.OptionsParagraphContext>(CheckOptionsParagraph);
        map.On<CobolParserCore.ArithmeticMethodContext>(CheckArithmeticMethod);
        map.On<CobolParserCore.DefaultRoundedClauseContext>(CheckDefaultRoundedClause);
        map.On<CobolParserCore.IntermediateRoundingClauseContext>(CheckIntermediateRoundingClause);
        map.On<CobolParserCore.FloatBinaryClauseContext>(CheckFloatBinaryClause);
        map.On<CobolParserCore.FloatDecimalClauseContext>(CheckFloatDecimalClause);
        map.On<CobolParserCore.OptionsInitializeClauseContext>(CheckOptionsInitializeClause);
        map.On<CobolParserCore.CurrencySignClauseContext>(CheckCurrencySignClause);
        map.On<CobolParserCore.XorOperatorContext>(CheckXorOperator);
        map.On<CobolParserCore.NegatedAbbreviatedRelationContext>(CheckNegatedAbbreviatedRelation);
        map.On<CobolParserCore.GoToStatementContext>(CheckGoToStatement);
        map.On<CobolParserCore.RoundedPhraseContext>(CheckRoundedPhrase);
        map.On<CobolParserCore.RetryPhraseContext>(CheckRetryPhrase);
        map.On<CobolParserCore.RecordLockPhraseContext>(CheckRecordLockPhrase);
        map.On<CobolParserCore.ReadIgnoringLockContext>(CheckReadIgnoringLock);
        map.On<CobolParserCore.InvokeStatementContext>(CheckInvokeStatement);
        map.On<CobolParserCore.CommunicationSectionContext>(CheckCommunicationSection);
        map.On<CobolParserCore.AcceptMessageCountStatementContext>(CheckAcceptMessageCountStatement);
        map.On<CobolParserCore.EnableStatementContext>(CheckEnableStatement);
        map.On<CobolParserCore.DisableStatementContext>(CheckDisableStatement);
        map.On<CobolParserCore.PurgeStatementContext>(CheckPurgeStatement);
        map.On<CobolParserCore.CommunicationReceiveStatementContext>(CheckCommunicationReceiveStatement);
        map.On<CobolParserCore.CommunicationSendStatementContext>(CheckCommunicationSendStatement);
        map.On<CobolParserCore.CommunicationKeyPhraseContext>(CheckCommunicationKeyPhrase);
        map.On<CobolParserCore.MessagingReceiveStatementContext>(CheckMessagingReceiveStatement);
        map.On<CobolParserCore.MessagingSendStatementContext>(CheckMessagingSendStatement);
        map.On<CobolParserCore.ValidateFacilityStatementContext>(CheckValidateFacilityStatement);
        map.On<CobolParserCore.ValidationClauseContext>(CheckValidationClause);
        map.On<CobolParserCore.ValidateValidPhraseContext>(CheckValidateValidPhrase);
        map.On<CobolParserCore.InlineMethodInvocationContext>(CheckInlineMethodInvocation);
        map.On<CobolParserCore.ObjectViewContext>(CheckObjectView);
        map.On<CobolParserCore.NonReceivableIdentifierContext>(CheckNonReceivableIdentifier);
        map.On<CobolParserCore.StartStatementContext>(CheckStartStatement);
        map.On<CobolParserCore.StartWithLengthContext>(CheckStartWithLength);
        map.On<CobolParserCore.StartKeyPhraseContext>(CheckStartKeyPhrase);
        map.On<CobolParserCore.ReadDirectionContext>(CheckReadDirection);
        map.On<CobolParserCore.ReadAdvancingOnLockContext>(CheckReadAdvancingOnLock);
        map.On<CobolParserCore.ExpressionArgumentContext>(CheckExpressionArgument);
        map.On<CobolParserCore.UsingParameterContext>(CheckUsingParameter);
        map.On<CobolParserCore.UsingByReferenceContext>(CheckUsingByReference);
        map.On<CobolParserCore.ComparisonExpressionContext>(CheckComparisonExpression);
        map.On<CobolParserCore.PrimaryConditionContext>(CheckPrimaryCondition);
        map.On<CobolParserCore.EvaluateSubjectContext>(CheckEvaluateSubject);
        map.On<CobolParserCore.EvaluateWhenItemContext>(CheckEvaluateWhenItem);
        map.On<CobolParserCore.ComputeStatementContext>(CheckComputeStatement);
        map.On<CobolParserCore.InvokeArgumentContext>(CheckInvokeArgument);
        map.On<CobolParserCore.FunctionArgumentContext>(CheckFunctionArgument);
        map.On<CobolParserCore.ConcatenationExpressionContext>(CheckConcatenationExpression);
        map.On<CobolParserCore.StringStatementContext>(CheckStringStatement);
        map.On<CobolParserCore.ComparisonOperatorContext>(CheckComparisonOperator);
        map.On<CobolParserCore.ProcedureNameContext>(CheckProcedureName);
        map.On<CobolParserCore.CobolWordContext>(CheckCobolWord);
        map.On<CobolParserCore.ReservedGatedWordContext>(CheckReservedGatedWord);
    }

    // The effective reserved-word set of the compilation group: the generated §2023:8.9 table composed with the
    // >>COBOL-WORDS overlay (RESERVE/UNDEFINE/SUBSTITUTE); ReservedWordSet.Default when the group has no directive.
    private readonly ReservedWordSet _reservedWords = reservedWords;

    // The group's >>COBOL-WORDS overrides. The reserved-word set above answers "is this word reserved"; this answers
    // "which keyword does this written word denote", which a raw string comparison gets wrong.
    private readonly CobolWordsMap _cobolWords = cobolWords;

    // One COBOL0901 per distinct word of a text, not one per occurrence; each text is walked with its own gates.
    private HashSet<string>? _flaggedWords;

    // One COBOL1567 per distinct over-long word of a text (the §2023:8.3.2.1 length ceiling).
    private HashSet<string>? _overlongWords;

    /// <summary>LABEL RECORDS (FD) — obsolete '85 element DELETED by ISO/IEC 1989:2002; the 2023 FD clause
    /// set (§2023:13.18) has no LABEL clause.</summary>
    private void CheckLabelRecordsClause(CobolParserCore.LabelRecordsClauseContext ctx)
    {
        Check(Constructs.LabelRecordsRemoved2002, "the FD LABEL RECORDS clause");
    }

    /// <summary>VALUE OF (FD) — obsolete '85 label-field clause, deleted 2002.</summary>
    private void CheckValueOfClause(CobolParserCore.ValueOfClauseContext ctx)
    {
        Check(Constructs.ValueOfRemoved2002, "the FD VALUE OF clause");
    }

    /// <summary>DATA RECORDS (FD **and** SD — one grammar rule, so ONE enforcement site). Keeps its pinned
    /// 0873.</summary>
    private void CheckDataRecordsClause(CobolParserCore.DataRecordsClauseContext ctx)
    {
        Check(Constructs.DataRecordsRemoved2002, "the FD/SD DATA RECORDS clause");
    }

    /// <summary>The RECORD clause's BYTES spelling (ISO §2023:13.18.43.2, all three general formats; §2023:13.18.43.3
    /// SR2 <i>"The words BYTES and CHARACTERS are synonymous and may be used interchangeably"</i>) — a
    /// COBOL-2023 ADDITION, gated here so `--std 85/2002/2014` does not accept a construct the targeted
    /// standard does not contain.
    /// <para>⛔ THE EDITION FACT IS DERIVED, NOT ASSUMED. Annex E.3.3 item 13 lists BYTES
    /// among the words that "have either been added to the list of context-sensitive words or the context in
    /// which they are reserved has been expanded", and that sentence is an OR — but §2023:8.10 gives BYTES exactly
    /// ONE construct, the RECORD clause, so there is no earlier context for 2023 to have EXPANDED and the
    /// first arm is the one that applies. CONTINUE AFTER … SECONDS is the precedent: SECONDS is in the same
    /// item-13 list and its phrase is gated the same way.</para>
    /// <para>⚖ ONLY THE WORD IS GATED, on BOTH counts. CHARACTERS is 1985-continuous and ungated, so a
    /// program that spells the clause the old way is untouched at every edition; and BYTES stays a
    /// <c>nameSlot</c> user word in <c>cobol-words.json</c>, so `01 BYTES PIC X.` remains legal COBOL-85
    /// source — the gate is on the CLAUSE, never on the word (§2023:8.10: a context-sensitive word used where the
    /// format does not permit it "is treated as a user-defined word").</para>
    /// <para>ONE ARM COVERS FD AND SD, because <c>recordClause</c> is one grammar rule shared by the file
    /// description entry and the sort-merge file description entry — the DATA RECORDS precedent directly
    /// above.</para></summary>
    private void CheckRecordClause(CobolParserCore.RecordClauseContext ctx)
    {
        if (ctx.BYTES() is not null)
            Check(Constructs.RecordClauseBytes2023, "the RECORD clause's BYTES phrase");
    }

    /// <summary>MULTIPLE FILE [TAPE] (I-O-CONTROL) — reel-sharing description, deleted 2002.</summary>
    private void CheckMultipleFileClause(CobolParserCore.MultipleFileClauseContext ctx)
    {
        Check(Constructs.MultipleFileTapeRemoved2002, "the I-O-CONTROL MULTIPLE FILE clause");
    }

    /// <summary>APPLY COMMIT (I-O-CONTROL, ISO §2023:12.4.6.3) — the commit-and-rollback facility, a COBOL-2023
    /// introduction (§2023:E.3.2 item 2), gated on RECOGNITION. The arm is the union grammar, so at
    /// --std 2014 <c>APPLY COMMIT ON F.</c> reaches here and names the edition where the {is2023()}? construct gate
    /// made it the closed-format refusal (COBOL1970). The §2023:12.4.6.3.3 syntax rules stay in the binder
    /// (<c>FileControlBinder.BindApplyCommitClause</c>); this gate only names the edition.</summary>
    private void CheckApplyCommitClause(CobolParserCore.ApplyCommitClauseContext ctx)
    {
        Check(Constructs.ApplyCommitClause2023, "the I-O-CONTROL APPLY COMMIT clause");
    }

    /// <summary>PADDING CHARACTER (file control entry) — the ANSI X3.23-1985 Sequential I-O block-fill
    /// character, DELETED from the standard: the 2023 file control entry's clauses are §2023:12.4.5.4–§2023:12.4.5.15
    /// and none is PADDING, and the word appears nowhere in the 2023 text (§2023:8.9's list runs PACKED-DECIMAL →
    /// PAGE). Parsed-and-ignored at 85/2002 (a compiler with no blocking model has nothing to pad — the
    /// MULTIPLE FILE / RERUN posture, and NIST SQ216A/SQ217A both write the clause), gated here: the registry row
    /// carries obsolete 2002 (COBOL0903; §2002:12.3.4.10, "an obsolete element in this International Standard") and
    /// removed 2014 (COBOL0902; §2014:E.2 item 19), both quoted from the edition texts (VCR row 7.20).
    /// <para>The clause parses at EVERY edition, so without this gate `--std 2023` would accept a clause the targeted
    /// standard does not contain and say nothing.</para></summary>
    private void CheckPaddingCharacterClause(CobolParserCore.PaddingCharacterClauseContext ctx)
    {
        Check(Constructs.PaddingCharacterRemoved2014, "the SELECT PADDING CHARACTER clause");
    }

    /// <summary>The three X3.23-1985 SOURCE-/OBJECT-COMPUTER clauses ISO 2002 deleted — MEMORY SIZE, SEGMENT-LIMIT and
    /// WITH DEBUGGING MODE, each its own registry row / VCR item (7.7, 7.8, 7.9). ⛔ They are MODELLED clauses:
    /// the gate reads the parsed NODE, never a token-TEXT scan over the
    /// <c>computerAttributes</c> sink, which runs to the period and so would also admit any other words at every
    /// edition in silence.</summary>
    private void CheckMemorySizeClause(CobolParserCore.MemorySizeClauseContext ctx)
    {
        Check(Constructs.MemorySizeRemoved2002, "the OBJECT-COMPUTER MEMORY SIZE clause");
    }

    private void CheckSegmentLimitClause(CobolParserCore.SegmentLimitClauseContext ctx)
    {
        Check(Constructs.SegmentLimitRemoved2002, "the OBJECT-COMPUTER SEGMENT-LIMIT clause");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 1, 49, Constructs.SegmentLimitRemoved2002, "the SEGMENT-LIMIT clause",
            "§1985:XVI.2.3.3 SR1: \"Segment-number must be an integer ranging in value from 1 through 49.\"");
    }

    private void CheckDebuggingModeClause(CobolParserCore.DebuggingModeClauseContext ctx)
    {
        Check(Constructs.DebuggingModeRemoved2014, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause");
    }

    /// <summary>The five identification comment paragraphs — obsolete '85 elements deleted 2002 (one registry row, the
    /// paragraph named per site).</summary>
    private void CheckAuthorParagraph(CobolParserCore.AuthorParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the AUTHOR paragraph");

    private void CheckInstallationParagraph(CobolParserCore.InstallationParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the INSTALLATION paragraph");

    private void CheckDateWrittenParagraph(CobolParserCore.DateWrittenParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-WRITTEN paragraph");

    private void CheckDateCompiledParagraph(CobolParserCore.DateCompiledParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-COMPILED paragraph");

    private void CheckSecurityParagraph(CobolParserCore.SecurityParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the SECURITY paragraph");

    /// <summary>REMARKS — in no held edition: the X3.23-1985 Identification Division general format
    /// (§1985:VI.3.2.1.1) prints only PROGRAM-ID and the five comment paragraphs above, the CODASYL Journal of
    /// Development 1968 having deleted REMARKS (§1985:A.2.5). The grammar recognizes it only so every edition
    /// refuses it by name, and <c>--permissive</c> warns instead.</summary>
    private void CheckRemarksParagraph(CobolParserCore.RemarksParagraphContext ctx) =>
        Check(Constructs.RemarksRemoved85, "the REMARKS paragraph");

    /// <summary>STOP literal (Format 2) — obsolete '85 element deleted 2002. The STOP RUN … WITH
    /// STATUS phrase (Format 1, a 2002 INTRODUCTION) is the disjoint alternative, gated in the same check.</summary>
    private void CheckStopStatement(CobolParserCore.StopStatementContext ctx)
    {
        if (ctx.literal() is not null || ctx.cobolWord() is not null)   // literal-1 written as a word too
            Check(Constructs.StopLiteralRemoved2002, "the STOP literal statement");
        // STOP RUN … WITH NORMAL/ERROR STATUS (Format 1) — a COBOL-2002 INTRODUCTION, a disjoint
        // alternative from the STOP literal (Format 2) removal above; both fire from this one check.
        if (ctx.statusPhrase() is not null)
            Check(Constructs.StopRunStatus2002, "the STOP RUN … WITH NORMAL/ERROR STATUS phrase");
    }

    /// <summary>USAGE … WITH NO SIGN (ISO §2023:13.18.60.4 GR11) — a COBOL-2023 addition. Recognition-based on the
    /// parsed noSignPhrase (NO SIGN is a modifier on Usage.Packed, which exists at every edition, so it cannot
    /// be keyed on the resolved Usage enum). The binder separately rejects NO SIGN on a non-Packed usage (1565)
    /// and an 'S' picture (SR31, 1566); this gate owns only the below-2023 introduction gate.
    /// <para>The USAGE clause's float FORMAT phrases (endianness-phrase / encoding-phrase, ISO §2023:13.18.60.2
    /// general format) are a COBOL-2014 addition and gate from the SAME check — a disjoint alternative, the
    /// STOP-statement precedent. Recognition-based for the same reason: the phrase is a MODIFIER, and the
    /// grammar tolerates it after any usageKeyword (the binder narrows — COBOL1716/1717/1718), so the
    /// resolved Usage enum cannot key it. A below-2014 program that writes it on a standard float usage draws
    /// this gate AND the usage keyword's own (usage-float-binary32-2014 etc.): two distinct 2014 language
    /// elements were written, and Annex A.3 item 18 names the phrase separately from item 17's usages.</para>
    /// <para>⛔ EACH PHRASE IS GATED ON THE USAGES THAT PRINT IT ALONE. On any other usage no edition has the construct, so
    /// "requires COBOL-2023" would be false of it; the binder's one screen refuses the phrase there by its own code
    /// (<see cref="DataBinder.UsagePrints"/> asks that screen's table), and it is the one report.</para></summary>
    private void CheckUsageClause(CobolParserCore.UsageClauseContext ctx)
    {
        if (ctx.noSignPhrase() is not null && DataBinder.UsagePrints(ctx, UsagePhrase.NoSign))
            Check(Constructs.UsagePackedNoSign2023, "USAGE PACKED-DECIMAL WITH NO SIGN");
        if (Array.Exists(ctx.floatFormatPhrase(), p =>
                DataBinder.UsagePrints(ctx, p.encodingPhrase() is null ? UsagePhrase.Endianness : UsagePhrase.Encoding)))
            Check(Constructs.UsageFloatFormatPhrase2014,
                "the USAGE clause's endianness-phrase / encoding-phrase");
    }

    /// <summary>CONTINUE AFTER arithmetic-expression SECONDS (ISO §2023:14.9.9) — the timed-pause phrase is a
    /// COBOL-2023 addition; plain CONTINUE is 1985-continuous. Recognition-based on the phrase's presence (the
    /// arithmeticExpression child ≡ the AFTER … SECONDS phrase); parse-arm so a below-edition occurrence names
    /// its edition even though the phrase would otherwise bind to a no-op.</summary>
    private void CheckContinueStatement(CobolParserCore.ContinueStatementContext ctx)
    {
        if (ctx.arithmeticExpression() is not null)
            Check(Constructs.ContinueAfter2023, "the CONTINUE AFTER … SECONDS phrase");
    }

    /// <summary>WRITE … BEFORE AFTER ADVANCING … (ISO Annex §2023:E.3.3 item 2 — <i>"Both BEFORE and AFTER are
    /// allowed together in WRITE ADVANCING"</i>) — specifying BOTH words on one WRITE is a COBOL-2023 addition.
    /// Gate on the CO-OCCURRENCE OF THE TWO WORDS, not on ADVANCING itself — a single BEFORE or AFTER is
    /// edition-invariant. ⛔ The gate does not read <c>writeAdvancePhrase().Length == 2</c>, which gates on a SECOND
    /// ADVANCING PHRASE that §2023:14.9.51.2 Format 1 never prints: the phrase's choice indicators
    /// enclose the two WORDS and there is exactly one <c>ADVANCING</c> operand. Recognition-based.</summary>
    private void CheckWriteBeforeAfter(CobolParserCore.WriteBeforeAfterContext ctx)
    {
        if (ctx.BEFORE() is not null && ctx.AFTER() is not null)
            Check(Constructs.WriteBeforeAndAfterAdvancing2023, "the combined WRITE BEFORE AFTER ADVANCING phrase");
    }

    /// <summary>PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11) — the infinite-loop phrase is a COBOL-2023 addition
    /// (plain UNTIL condition is edition-invariant). Recognition-based on the EXIT alternative of the ONE
    /// <c>performUntilTarget</c> rule every UNTIL of a PERFORM shares (the until-phrase's, and the superset EXIT
    /// after a varying-phrase or AFTER level that §2023:14.9.28.3 SR8 refuses at bind), so a
    /// below-2023 occurrence names its edition in every position. Parse-arm, so it reports even though the
    /// statement drops to a bound control node.</summary>
    private void CheckPerformUntilTarget(CobolParserCore.PerformUntilTargetContext ctx)
    {
        if (ctx.EXIT() is not null)
            Check(Constructs.PerformUntilExit2023, "the PERFORM UNTIL EXIT phrase");
    }

    /// <summary>A PERFORM varying-phrase whose BY phrase is OMITTED — ISO §2023:14.9.28.4 GR12, "For any BY phrase that is
    /// omitted, the augment value is 1" — is a post-1985 form (perform-varying-by-omitted-2002; VCR row 7.42):
    /// §2002:14.8.27.3 GR9 states the same rule, and COBOL-85's VARYING and AFTER phrases each write BY
    /// (§1985:VI.6.21.4 GR10d augments by "literal-2 or the value of the data item referenced by identifier-4"; the
    /// edge is quoted). The VARYING phrase and each AFTER phrase
    /// is its own BY site, so each is reported where it is written.</summary>
    private void CheckPerformVarying(CobolParserCore.PerformVaryingContext ctx)
    {
        if (ctx.BY() is null)
        {
            using var _ = Sink.At(ctx);
            Check(Constructs.PerformVaryingByOmitted2002, "a VARYING phrase with no BY phrase");
        }
    }

    /// <summary>An AFTER phrase of a PERFORM varying-phrase with its BY phrase omitted — the twin site of
    /// <see cref="CheckPerformVarying"/> (§2023:14.9.28.4 GR12; perform-varying-by-omitted-2002).</summary>
    private void CheckPerformVaryingAfter(CobolParserCore.PerformVaryingAfterContext ctx)
    {
        if (ctx.BY() is null)
        {
            using var _ = Sink.At(ctx);
            Check(Constructs.PerformVaryingByOmitted2002, "an AFTER phrase with no BY phrase");
        }
        // ISO/IEC 1989:2002 Annex F.2 item 91: "The AFTER phrase is allowed in an inline PERFORM" — a COBOL-85
        // inline PERFORM varied one identifier (inline-perform-after-2002). An inline PERFORM's
        // options hang under its performInlineHead; an out-of-line PERFORM's under the statement itself.
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null and not CobolParserCore.PerformStatementContext; a = a.Parent)
            if (a is CobolParserCore.PerformInlineHeadContext)
            {
                using var _ = Sink.At(ctx);
                Check(Constructs.InlinePerformAfter2002, "an AFTER phrase in an inline PERFORM");
                break;
            }
    }

    // The ISO/IEC 1989:2002 Annex F.2 relaxations of COBOL-85 restrictions (VCR row 7.47): each F.2 "formerly" statement is the
    // rule for the 85 edge. Those whose identity is a resolved fact (a CALL operand's level, a class condition's alphabet-name, a
    // qualified index-name) are asked in the binder; the rest are syntax, recognised here and in the gates of their fragments.

    /// <summary>F.2 item 90: "A paragraph-name is not required at the beginning of the procedure division or a
    /// section" — at COBOL-85 the first sentence of the procedure division follows a paragraph-name.</summary>
    private void CheckProcedureDivision(CobolParserCore.ProcedureDivisionContext ctx)
    {
        CheckLeadingSentences(ctx.sentence(), "the procedure division");
    }

    /// <summary>F.2 item 90's one test, asked of the procedure division and of each section
    /// (<see cref="CheckSectionDefinition"/>) and of each declarative section (<see cref="CheckDeclarativeSection"/>),
    /// which asks it of the sentences AFTER its USE statement: the USE statement itself is the section's first
    /// sentence at every edition (ISO §2023:14.2.1 Format 1, "use-statement.").</summary>
    private void CheckLeadingSentences(CobolParserCore.SentenceContext[] sentences, string where)
    {
        if (sentences.Length == 0) return;
        using var _ = Sink.At(sentences[0]);
        Check(Constructs.ProcedureWithoutLeadingParagraph2002, $"a sentence before the first paragraph-name of {where}");
    }

    /// <summary>F.2 item 33: "The conditional phrases in the ACCEPT, ADD, CALL, COMPUTE, DELETE, DISPLAY, DIVIDE,
    /// MULTIPLY, READ, RECEIVE, REWRITE, START, STRING, SUBTRACT, UNSTRING, and WRITE statements may be specified in
    /// any order" (§2002:F.2; RETURN's twin is §2023:14.9.34.3 SR4). COBOL-85 writes them "in the sequence given in the
    /// general formats" (§1985:IV.2.1), the positive phrase before its NOT twin. Every statement's phrases are the
    /// ONE <c>conditionalPhrases</c> rule (kb/Work PB3830), so this one visit covers every owner, and the printed
    /// order is the owner's row in <see cref="ConditionalPhraseAssociation.Owners"/>.</summary>
    private void CheckConditionalPhrases(CobolParserCore.ConditionalPhrasesContext ctx)
    {
        if (ConditionalPhraseAssociation.OutOfPrintedOrder(ctx) is { } breach)
        {
            using var _ = Sink.At(breach.Phrase);
            Check(Constructs.ConditionalPhrasesAnyOrder2002,
                $"the {breach.Statement} statement writes {breach.Kind.Words} after {breach.PrintedAfter.Words}, and "
                + $"its COBOL-85 general format prints {breach.Kind.Words} first");
        }
    }

    /// <summary>F.2 item 61: "The GLOBAL clause may be specified in level 1 data description entries in the linkage
    /// section." The item's subject is the DATA DESCRIPTION entry, so the gate asks the clause's host: the one
    /// <c>globalClause</c> is also a constant entry's, and a constant entry is not one.</summary>
    private void CheckGlobalClause(CobolParserCore.GlobalClauseContext ctx)
    {
        if (ctx.Parent is CobolParserCore.DataDescriptionClauseContext && HasAncestor<CobolParserCore.LinkageSectionContext>(ctx))
            Check(Constructs.LinkageGlobal2002, "the GLOBAL clause in the linkage section");
    }

    /// <summary>F.2 item 75: "A figurative constant beginning with ALL may be specified as the TO literal in the
    /// INSPECT CONVERTING statement."</summary>
    private void CheckInspectConvertingPhrase(CobolParserCore.InspectConvertingPhraseContext ctx)
    {
        if (ctx.sendingOperand() is [_, var to, ..] && to.Start.Type == CobolLexer.ALL)
        {
            using var _ = Sink.At(to);
            Check(Constructs.InspectConvertingToAll2002, $"the INSPECT CONVERTING operand TO {WrittenSource.Of(to)}");
        }
    }

    /// <summary>F.2 item 112: "A RELATIVE KEY clause may be specified by itself in a file control entry. Previously,
    /// RELATIVE KEY was required to be specified as a phrase of the ACCESS MODE clause" — so at COBOL-85 it follows
    /// the ACCESS MODE clause directly.</summary>
    private void CheckRelativeKeyClause(CobolParserCore.RelativeKeyClauseContext ctx)
    {
        if (ctx.Parent is CobolParserCore.FileControlClausesContext clause
            && clause.Parent is CobolParserCore.FileControlClauseGroupContext entry)
        {
            var clauses = entry.fileControlClauses();
            int at = Array.IndexOf(clauses, clause);
            if (at <= 0 || clauses[at - 1].accessModeClause() is null)
                Check(Constructs.RelativeKeyClauseAlone2002, "a RELATIVE KEY clause that is not a phrase of the ACCESS MODE clause");
        }
    }

    /// <summary>F.2 item 133: "An arithmetic expression may now be used as a subscript, not just the forms
    /// data-name + integer and data-name - integer." A COBOL-85 subscript is an integer, or a data-name or
    /// index-name optionally followed by + or - and an integer; any other expression is the 2002 form. Only a
    /// data reference's own subscripts are asked: a function's argument list is the same rule's node.
    /// <para>⛔ THE 1985 FORMS ARE ASKED WHOLE, not by shape alone: integer-1 is an integer that
    /// "may be signed and, if signed, it must be positive" (§1985:IV.4.3.8.2.3 SR6), and integer-2 and integer-3
    /// take §1985:III.2's default, "neither signed nor zero". So <c>ELEM (1.5)</c>, <c>ELEM (-1)</c> and
    /// <c>ELEM (I + 0)</c> are no 1985 subscript: each is an arithmetic expression, the 2002 form. SR5's other
    /// half, a data-name-2 that is "a numeric elementary item representing an integer", needs the item's
    /// description and is asked by the binder (<c>SubscriptBinder.ScreenCobol85SubscriptDataNames</c>); both ask <see cref="Cobol85OperandForms"/>.</para>
    /// <para>The binder has read each list by the declarations (<c>WrittenListReader.ReadByDeclarations</c>): in
    /// <c>FUNCTION MIN (A (- B))</c> with A no table the paren begins the second argument, legal at COBOL-85 (§1985:VI.6.2.3 SR4),
    /// and is no subscript list.</para></summary>
    private void CheckSubscriptPart(CobolParserCore.SubscriptPartContext ctx)
    {
        if (ctx.Parent is CobolParserCore.DataReferenceSuffixContext or CobolParserCore.QualificationContext
            && ctx.subscriptList() is { } list)
            foreach (var item in list.subscriptItem())
                if (!Cobol85OperandForms.IsSubscript(item))
                {
                    using var _ = Sink.At(item);
                    Check(Constructs.SubscriptArithmeticExpression2002, $"the arithmetic-expression subscript {WrittenSource.Of(item)}");
                }
    }

    /// <summary>F.2 item 139: "The sending operand [of UNSTRING] may be reference modified." §1985:VI.6.27.3 SR7,
    /// "Identifier-1 must not be reference modified", is a property of the OPERAND, so it is asked of every
    /// alternative of <c>sendingIdentifier</c>: a data-name, and a function-identifier (§1985:IV.4.3.8.3.3 SR2 lets an
    /// alphanumeric function be reference-modified) or an inline method invocation whose result carries a
    /// reference modifier (the function form compiled at --std 85).</summary>
    private void CheckUnstringStatement(CobolParserCore.UnstringStatementContext ctx)
    {
        if (ctx.sendingIdentifier() is { } sender && IsReferenceModified(sender))
        {
            using var _ = Sink.At(sender);
            Check(Constructs.UnstringSenderReferenceModified2002, "a reference-modified UNSTRING sending operand");
        }
    }

    /// <summary>An empty argument list after a function name: §1985:IV.4.3.8.3.2 writes the parentheses
    /// only around a braced <c>{ argument-1 } ...</c>, and §1985:IV.2.1.4 says "one of the options contained within the
    /// braces must be either explicitly specified or implicitly selected"; ISO/IEC 1989:2002 8.4.2.2.1 brackets the
    /// argument inside them (its 8.4.2.2.2 SR4 NOTE writes <c>FUNCTION RANDOM ()</c>). Recognition-based, so a function
    /// the bind refuses is gated too; the keyword-omitted forms need a REPOSITORY entry, itself a 2002 introduction.</summary>
    private void CheckFunctionCall(CobolParserCore.FunctionCallContext ctx)
    {
        if (ctx.FNARG_LPAREN() is { } open && ctx.functionArgList() is null)
        {
            using var _ = Sink.At(open.Symbol);
            Check(Constructs.FunctionEmptyArgumentList2002, "an empty function argument list '( )'");
        }
    }

    /// <summary>Whether an UNSTRING sending operand, whichever alternative it is, is written with a reference
    /// modifier. A <c>refModPart</c> of a function call or an inline invocation is always the result's reference
    /// modifier (an argument list is a <c>subscriptPart</c>; <c>IntrinsicBinder.FinishIntrinsic</c>).</summary>
    private static bool IsReferenceModified(CobolParserCore.SendingIdentifierContext sender) =>
        sender.dataReference() is { } data ? ReferenceResolver.ReadWritten(data).IsReferenceModified
        : sender.functionCall() is { } call ? call.refModPart().Length > 0
        : sender.inlineMethodInvocation() is { } invocation && invocation.refModPart().Length > 0;

    /// <summary>SEARCH and SEARCH ALL identifier-1 written with a subscript. ISO §2023:14.9.37.3 SR2 and SR3
    /// permit the enclosing tables' subscripts; §2002:14.8.34.2 SR1 and §2014:14.9.34.2 SR1 say
    /// "Identifier-1 shall not be subscripted or reference modified", so a subscript on identifier-1 is a COBOL-2023 permission
    /// (<see cref="Constructs.SearchIdentifier1EnclosingSubscript2023"/>). Recognition-based: whether a subscript is an
    /// enclosing table's or the searched level's (which COBOL2075 refuses at every edition) is the table's resolved arity,
    /// but below 2023 neither is legal, and the gate must survive a table the bind cannot resolve. Both
    /// formats print the same operand, so both visitors ask the one body.</summary>
    private void CheckSearchStatement(CobolParserCore.SearchStatementContext ctx)
    {
        CheckSearchIdentifier1("SEARCH", ctx.dataReference());
    }

    private void CheckSearchAllStatement(CobolParserCore.SearchAllStatementContext ctx)
    {
        CheckSearchIdentifier1("SEARCH ALL", ctx.dataReference());
    }

    private void CheckSearchIdentifier1(string verb, CobolParserCore.DataReferenceContext identifier1)
    {
        if (!identifier1.dataReferenceSuffix().Any(s => s.subscriptPart() is not null || s.qualification()?.subscriptPart().Length > 0)) return;
        using var _ = Sink.At(identifier1);
        Check(Constructs.SearchIdentifier1EnclosingSubscript2023, $"{verb} {WrittenSource.Of(identifier1)}: identifier-1 is subscripted");
    }

    private static bool HasAncestor<T>(Antlr4.Runtime.RuleContext ctx) where T : Antlr4.Runtime.RuleContext
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is T) return true;
        return false;
    }

    /// <summary>The Format-3 (exception-checking) PERFORM (ISO §2023:14.9.28.2 Format 3) — a COBOL-2023 addition.
    /// Recognition-based on any WHEN / WHEN OTHER / WHEN COMMON / FINALLY phrase or a [WITH] LOCATION head (the
    /// same discriminator the binder uses); disjoint from the UNTIL EXIT gate above. Parse-arm so a below-2023
    /// occurrence names its edition even though it binds to a BoundExceptionPerform.</summary>
    private void CheckPerformStatement(CobolParserCore.PerformStatementContext ctx)
    {
        // The ONE Format-3 discriminator, shared with the binder (PerformFormat.IsFormat3), so the
        // COBOL0900 gate here and the COBOL0899 staged-reject there cannot drift apart.
        if (PerformFormat.IsFormat3(ctx))
            Check(Constructs.PerformExceptionChecking2023, "the Format-3 (exception-checking) PERFORM");
    }

    /// <summary>OPEN … REVERSED — obsolete '85 tape phrase deleted 2002 (NO REWIND stays — it survives
    /// into 2023 §2023:14.9.26).</summary>
    private void CheckOpenFileSpec(CobolParserCore.OpenFileSpecContext ctx)
    {
        if (ctx.REVERSED() is not null)
            Check(Constructs.OpenReversedRemoved2002, "the OPEN REVERSED phrase");
    }

    /// <summary>CLOSE … WITH LOCK — REMOVED 2014→2023 (Annex E deletion; VCR row 7).</summary>
    private void CheckCloseOption(CobolParserCore.CloseOptionContext ctx)
    {
        if (ctx.LOCK() is not null)
            Check(Constructs.CloseWithLockRemoved2023, "the CLOSE WITH LOCK phrase");
    }

    /// <summary>EXIT METHOD / EXIT FUNCTION — introduced 2002 (0900 below), REMOVED 2023 (Annex E; VCR rows
    /// 5/6) — the dual-obligation window rows; EXIT PROGRAM — ARCHAIC in 2023 (0903 warning; VCR 89).</summary>
    private void CheckExitStatement(CobolParserCore.ExitStatementContext ctx)
    {
        if (ctx.methodKeyword() is not null)
            Check(Constructs.ExitMethodWindow, "the EXIT METHOD statement");
        else if (ctx.FUNCTION() is not null)
            Check(Constructs.ExitFunctionWindow, "the EXIT FUNCTION statement");
        else if (ctx.PROGRAM() is not null)
        {
            Check(Constructs.ExitProgramArchaic2023, "the EXIT PROGRAM statement");
            // ISO/IEC 1989:2002 Annex F.2 item 50: "EXIT PROGRAM is allowed to appear as other than the last
            // statement in a consecutive sequence of imperative statements" (exit-program-not-last-2002).
            // §1985:X.5.4.3 SR1 asks that EXIT PROGRAM be the last statement of a consecutive sequence of
            // IMPERATIVE statements, so a conditional statement after it (an IF without END-IF, READ ... AT END)
            // ends the imperative run and is no violation: the one predicate the GO TO rule asks.
            if (ctx.Parent is CobolParserCore.StatementContext stmt && !StatementPosition.Of(stmt).EndsImperativeRun)
                Check(Constructs.ExitProgramNotLast2002, "an EXIT PROGRAM statement that another statement of its sequence follows");
        }
        else if (ctx.SECTION() is not null)   // §2023:14.9.14 Format 4 — a COBOL-2002 structured-exit introduction
            Check(Constructs.ExitSection2002, "the EXIT SECTION statement");
        else if (ctx.PARAGRAPH() is not null)   // §2023:14.9.14.2 Format 4 — the COBOL-2002 EXIT PARAGRAPH twin of EXIT SECTION
            Check(Constructs.ExitParagraph2002, "the EXIT PARAGRAPH statement");
        else if (ctx.PERFORM() is not null)     // §2023:14.9.14.2 Format 3 — EXIT PERFORM [CYCLE], a COBOL-2002 structured exit
            Check(Constructs.ExitPerform2002, "the EXIT PERFORM statement");
    }

    /// <summary>An IF statement has END-IF or the NEXT SENTENCE phrase, never both (COBOL7486). COBOL-85 states it as a syntax
    /// rule, §1985:VI.6.16.3 SR3; the later editions print it as two general formats: Format 1 (delimited) ends in END-IF and
    /// takes statements only, Format 2 (historic) takes NEXT SENTENCE and has no END-IF (§2002:14.8.18.1, §2014:14.9.18.1,
    /// §2023:14.9.19.2). The NEXT SENTENCE phrase of THIS IF is a statement of one of its two arms; a nested IF's phrase is
    /// that IF's own.</summary>
    private void CheckIfStatement(CobolParserCore.IfStatementContext ctx)
    {
        if (ctx.END_IF() is not null)
            foreach (var block in ctx.statementBlock())
                foreach (var s in block.statement())
                    if (s.nextSentenceStatement() is { } next)
                    {
                        using var _ = Sink.At(next);
                        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.NextSentenceWithEndIf.Code, DiagnosticSeverity.Error,
                            DiagnosticCatalog.NextSentenceWithEndIf.Id,
                            "an IF statement with the END-IF phrase has the NEXT SENTENCE phrase — "
                            + Edition.Cite(
                                "§1985:VI.6.16.3 SR3: \"If the END-IF phrase is specified, the NEXT SENTENCE phrase must not be specified.\"",
                                TwoFormats + "§2023:14.9.19.2).", TwoFormats + "§2002:14.8.18.1).", TwoFormats + "§2014:14.9.18.1).")
                            + " Write CONTINUE in place of NEXT SENTENCE, or remove END-IF and end the sentence with a period.",
                            "NEXT SENTENCE",
                            DiagnosticCatalog.NextSentenceWithEndIf.IsoSection));
                    }
    }

    private const string TwoFormats = "Format 1 (delimited) ends in END-IF and takes statements only, and Format 2 (historic), "
        + "which takes NEXT SENTENCE, has no END-IF (ISO ";

    /// <summary>NEXT SENTENCE — ARCHAIC from 2002 (§2002:G.1 item 3; 0903 warning; VCR 90).</summary>
    private void CheckNextSentenceStatement(CobolParserCore.NextSentenceStatementContext ctx)
    {
        Check(Constructs.NextSentenceArchaic2002, "the NEXT SENTENCE phrase");
    }

    /// <summary>RERUN (I-O-CONTROL) — the '85 checkpoint hint, deleted 2002. At 85 the integer-1 RECORDS form writes its
    /// rerun information and the other forms have no effect.</summary>
    private void CheckRerunClause(CobolParserCore.RerunClauseContext ctx)
    {
        Check(Constructs.RerunRemoved2002, "the I-O-CONTROL RERUN clause");
    }

    /// <summary>USE FOR DEBUGGING — the '85 debug facility's declarative, deleted 2002 with the whole
    /// facility. Sub-shape gate on the one useStatement rule (the STOP-literal pattern).</summary>
    private void CheckUseStatement(CobolParserCore.UseStatementContext ctx)
    {
        if (ctx.DEBUGGING() is not null)
            Check(Constructs.UseForDebuggingRemoved2002, "the USE FOR DEBUGGING declarative");
        // The EC-model declarative formats (Exec Step E — folded from the ProcedureTableBuilder inline
        // gates): F4 = USE AFTER {EXCEPTION OBJECT | EO} (§2023:14.9.49.2, the EC-OO selector); F3 = USE AFTER
        // {EXCEPTION CONDITION | EC} (§2023:14.9.49.2). Both are 2002 introductions, recognized from the
        // alternative's own tokens (recognition-based, never a bound-arm drop).
        if (ctx.OBJECT() is not null || ctx.EO() is not null)
            Check(Constructs.UseAfterExceptionObject2002, "USE AFTER EXCEPTION OBJECT (Format 4)");
        else if (ctx.CONDITION() is not null || ctx.EC() is not null)
            Check(Constructs.UseAfterExceptionCondition2002, "USE AFTER EXCEPTION CONDITION (Format 3)");
        // Format 1's two words that COBOL-85 underlines and ISO/IEC 1989:2002 does not (§1985:VII.4.6.2 prints
        // `USE AFTER STANDARD {EXCEPTION | ERROR} PROCEDURE ON`): PROCEDURE, which 2002 Annex F.2 item 141 names
        // ("The word PROCEDURE, previously required, is optional"; use-without-procedure-2002), and
        // AFTER, which F.2 does not name and the 2002 format prints optional (use-without-after-2002).
        // Both are asked of the one statement, so a USE that omits both names both.
        else if (ctx.useOnTarget() is not null)
        {
            if (ctx.AFTER() is null)
                Check(Constructs.UseWithoutAfter2002, "a USE STANDARD EXCEPTION/ERROR statement without the word AFTER");
            if (ctx.PROCEDURE() is null)
                Check(Constructs.UseWithoutProcedure2002, "a USE AFTER EXCEPTION/ERROR statement without the word PROCEDURE");
        }
    }

    /// <summary>A section-header segment-number — the '85 Segmentation module's priority number, deleted
    /// 2002. At 85, and under --permissive where the number keeps that meaning (<see cref="Segmentation.MeaningKept"/>), its
    /// range is checked here (<see cref="ScreenSegmentNumber"/>); the binder reads the number into the
    /// section (<see cref="Segmentation.ValueOf"/>) for the module's flow restrictions and the initial state of an
    /// independent segment (VCR row 7.18).</summary>
    private void CheckSectionDefinition(CobolParserCore.SectionDefinitionContext ctx)
    {
        if (ctx.integerLiteral() is not null)
            Check(Constructs.SegmentNumbersRemoved2002,
                $"the segment-number on section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 0, 99, Constructs.SegmentNumbersRemoved2002,
            $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
            "§1985:XVI.3.2.3 SR1: \"The segment-number must be an integer ranging in value from 0 through 99.\"");
        CheckLeadingSentences(ctx.sentence(), $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
    }

    /// <summary>The declarative-section twin of <see cref="CheckSectionDefinition"/> (one registry row, the site named per header).
    /// ALSO the '85 comment-treatment seam (row 7.17): without WITH DEBUGGING MODE, X3.23-1985 compiles a USE FOR DEBUGGING
    /// section as if it were comment lines, so the walk visits ONLY the USE statement (its ≥2002 0902 gate must still fire) and
    /// never the section body, keeping the §2023:8.9 funnel off the DEBUG-* register references inside (DB103M is the corpus
    /// witness).</summary>
    private Descent CheckDeclarativeSection(CobolParserCore.DeclarativeSectionContext ctx)
    {
        if (ctx.integerLiteral() is not null)
            Check(Constructs.SegmentNumbersRemoved2002,
                $"the segment-number on declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 0, 49, Constructs.SegmentNumbersRemoved2002,
            $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
            "§1985:XVI.3.2.3 SR3: \"Sections in the declaratives must contain segment-numbers less than 50.\"");
        if (!InDebuggingMode(ctx)
            && ctx.sentence() is { Length: > 0 } sentences
            && sentences[0].statement() is { Length: 1 } first
            && first[0].useStatement() is { } use && use.DEBUGGING() is not null)
        {
            // Positioned, as the walk positions every child: the 0902 names the USE statement, not the section header.
            Walk.VisitPositioned(use);
            return Descent.None;
        }
        // The sentences after the USE statement are F.2 item 90's too (ISO §2023:14.2.1 Format 1 prints
        // "use-statement. [ sentence ] … [ paragraph-name-1. …]").
        if (ctx.sentence() is { Length: > 1 } declared)
            CheckLeadingSentences(declared[1..], $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        return Descent.Children;
    }

    /// <summary>Whether the source unit <paramref name="ctx"/> stands in is in WITH DEBUGGING MODE (the X3.23-1985 compile-time
    /// debug switch; VCR Table 7 row 7.17). The nearest unit's answer is the one <c>DebuggingLineRewriter</c> decided for it,
    /// containment included (§2023:12.3.5.4 GR1).</summary>
    private bool InDebuggingMode(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.ProgramUnitContext or CobolParserCore.NestedProgramContext or CobolParserCore.MethodDefinitionContext
                or CobolParserCore.ClassDefinitionContext or CobolParserCore.InterfaceDefinitionContext)
                return debuggingModes.IsOn((Antlr4.Runtime.ParserRuleContext)a);
        return false;
    }

    /// <summary>The BASED clause (ISO §2023:13.18.5) — a COBOL-2002 introduction (a storage template with an implicit
    /// data-address pointer). The level-01/77 placement SR stays in the binder; this gate only names the edition.</summary>
    private void CheckBasedClause(CobolParserCore.BasedClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.BasedClause2002, "the BASED clause");
    }

    /// <summary>The ALIGNED clause (ISO §2023:13.18.1) — a COBOL-2002 introduction (§2023:8.9 reserves ALIGNED from 2002;
    /// it aligns a bit group item or elementary bit data item on the first bit of the first available byte,
    /// §2023:13.18.1.4 GR1). Parse-arm (recognition) like the BASED / ANY LENGTH gates: <c>DataItem.IsAligned</c> is
    /// CLEARED by <c>CheckAlignedClauses</c> on a §2023:13.18.1.3 SR1 violation, so a bound-arm home would drop the
    /// 0900 on exactly the declaration-error paths. The SR1 subject rule stays bind-time (COBOL1942) and the
    /// GR1/GR2 layout effect lives at the ONE bit-layout site.</summary>
    private void CheckAlignedClause(CobolParserCore.AlignedClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.AlignedClause2002, "the ALIGNED clause");
    }

    /// <summary>The GROUP-USAGE clause (ISO §2023:13.18.29) — a COBOL-2002 introduction (a bit group / national group,
    /// data-model design D20). SR1–SR3 stay in the binder (COBOL1653 + the shared §2023:13.18.60.4 GR1
    /// leaf conformance); this gate only names the edition.</summary>
    private void CheckGroupUsageClause(CobolParserCore.GroupUsageClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.GroupUsageClause2002, "the GROUP-USAGE clause");
    }

    /// <summary>The ANY LENGTH clause (ISO §2023:13.18.2) — a COBOL-2002 introduction (a LINKAGE item whose length
    /// tracks the corresponding argument at runtime, GR1). Parse-arm (recognition) like the BASED gate:
    /// <c>DataItem.IsAnyLength</c> is cleared by the binder on every SR1/SR2/SR3/SR4 shape violation, so a
    /// bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.2 placement SRs
    /// stay bind-time (DataBinder.BindEntry + the unit/method sweeps).</summary>
    private void CheckAnyLengthClause(CobolParserCore.AnyLengthClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.AnyLengthClause2002, "the ANY LENGTH clause");
    }

    /// <summary>The DYNAMIC LENGTH clause (ISO §2023:8.5.1.10 / §2023:13.18.19) — a COBOL-2014 introduction (a
    /// variable-length, minimum-length-zero PIC X/N elementary string). Parse-arm (recognition) like the ANY
    /// LENGTH gate: <c>DataItem.IsDynamicLength</c> is cleared by the binder on every SR1/SR18 shape violation,
    /// so a bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.19.3 /
    /// §2023:13.16.3 SR18 shape SRs stay bind-time (DataBinder.BindEntry, COBOL1561/1563/2258).</summary>
    private void CheckDynamicLengthClause(CobolParserCore.DynamicLengthClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.DynamicLengthItem2014, "the DYNAMIC LENGTH clause");
    }

    /// <summary>The PICTURE EDITING phrase (ISO §2023:13.18.40.2 Format 1) — a COBOL-2023 introduction (user-defined
    /// picture editing via the new reserved word EDITING; Annex E.3.3 item 19). Recognition-based on the presence
    /// of an <c>editingPhrase</c> under the picture clause: the phrase is a purely syntactic 2023 marker wherever
    /// it appears, and <c>PictureAnalyzer</c> RECOVERS the item on the render-staged (sign-control / multi-char /
    /// floating) forms, so a bound-arm gate would drop the 0900 on those paths. NOT <c>InGatedDataEntry</c>-guarded —
    /// unlike BASED/ANY LENGTH, a PICTURE clause legally carries EDITING in the report section too. Fires once per
    /// editing-bearing PICTURE clause; the §2023:13.18.40.3 SR8–SR25 shape rules stay bind-time (PictureAnalyzer,
    /// COBOL1591–1602).</summary>
    private void CheckPictureClause(CobolParserCore.PictureClauseContext ctx)
    {
        if (ctx.editingPhrase().Length > 0) Check(Constructs.PictureEditing2023, "the PICTURE EDITING phrase");
        // PICTURE format 2 (the LOCALE phrase, §2023:13.18.40.2) — a COBOL-2002 introduction with the locale
        // facility (A.4.9 item 8 T6). Recognition-based here in the PARSE arm because the
        // binder recovers/clears on every SR32–SR37 violation, so a bound-arm gate would drop the 0900 on
        // exactly those paths. NOT also in PicInfo.ConstructId — the two arms are disjoint by the class
        // contract and a double gate doubles the diagnostic.
        if (ctx.pictureLocalePhrase() is not null) Check(Constructs.PictureLocaleFormat22002, "the PICTURE LOCALE phrase (format 2)");
    }

    /// <summary>The Format 2 (table) VALUE clause (ISO §2023:13.18.40 → §2023:13.18.63.2) — a COBOL-2002 introduction
    /// (literals keyed to OCCURS occurrences by a mandatory FROM (subscript) phrase). Recognition-based on the
    /// presence of a <c>valueClauseTablePhrase</c>: the binder DROPS the table spec on every §2023:13.18.63.3 SR
    /// violation (no OCCURS, bad subscript, …), so a bound-arm gate would lose the 0900 on those paths — the
    /// TYPEDEF/ANY LENGTH drop-proof lesson. Fires once per written table VALUE; the SR16–SR23 shape rules stay
    /// bind-time (DataBinder, COBOL1585–1590).</summary>
    private void CheckValueClause(CobolParserCore.ValueClauseContext ctx)
    {
        if (ctx.valueClauseTablePhrase().Length > 0) Check(Constructs.ValueTableFormat2002, "the Format 2 (table) VALUE clause");
        // A report entry's VALUE clause is `VALUE IS literal-1` at COBOL-85 (§1985:XIII.3.22.2); ISO/IEC 1989:2002
        // 13.16.61.1 Format 4 adds the VALUES spelling (report-value-forms-2002). Its more-than-one
        // literal form needs a repeating entry (COBOL2012), each of which is already a 2002 form.
        if (ctx.VALUES() is { } values && InReportGroupEntry(ctx))
        {
            using var _ = Sink.At(values.Symbol);
            Check(Constructs.ReportValueForms2002, "the VALUES spelling of the VALUE clause (report group description)");
        }
        // ISO/IEC 1989:2002 Annex F.2 item 145: the data-item and table formats of the VALUE clause "may be specified
        // in data descriptions in the linkage section and in the file section and for items described with the
        // EXTERNAL clause" (value-clause-linkage-file-external-2002). A condition-name entry's
        // VALUE (level 88) is another format, outside InGatedDataEntry.
        if (InGatedDataEntry(ctx))
        {
            string? where = HasAncestor<CobolParserCore.LinkageSectionContext>(ctx) ? "the linkage section"
                : HasAncestor<CobolParserCore.FileSectionContext>(ctx) ? "the file section"
                : _inExternalRecord ? "an EXTERNAL data item" : null;
            if (where is not null)
                Check(Constructs.ValueClauseLinkageFileExternal2002, $"a VALUE clause in {where}");
        }
    }

    /// <summary>The Format 3 <c>[ WHEN SET TO FALSE IS literal-4 ]</c> phrase (ISO §2023:13.18.63.2 format 3) — a
    /// COBOL-2002 introduction, with the <c>SET … TO FALSE</c> arm it exists to feed (§2023:14.9.39.4 GR7 /
    /// §2023:13.18.63.4 GR20). Recognition-based on the dedicated <c>valueClauseFalsePhrase</c> node for the same
    /// drop-proof reason as the table format above: the binder abandons literal-4 on a §2023:13.18.63.3 SR2/SR4/SR5
    /// category violation and on a non-literal operand, so a bound-arm gate would lose the 0900 on exactly
    /// the paths that already went wrong..
    /// <para>The edge is QUOTED: COBOL-85's condition-name VALUE clause is Format 2 with no FALSE
    /// phrase (§1985:VI.5.15.5 GR2), §2002:13.16.61.3 GR17 places "the value of literal-4 from the FALSE phrase" in the
    /// conditional variable, and §2002:F.2 item 144 states the change ("The WHEN SET TO FALSE phrase allows
    /// specification of a FALSE condition value").</para></summary>
    private void CheckValueClauseFalsePhrase(CobolParserCore.ValueClauseFalsePhraseContext ctx)
    {
        Check(Constructs.ValueFalsePhrase2002, "the VALUE clause's WHEN SET TO FALSE phrase");
    }

    /// <summary><c>SET condition-name+ TO FALSE</c> (ISO §2023:14.9.39 Format 4's FALSE arm) — a COBOL-2002
    /// introduction on the same derived authority as its VALUE-clause half; COBOL-85's Format 4 carries the
    /// TRUE arm only, which is why the gate keys on the FALSE_ token and not on the statement. Recognition-
    /// based so it survives the §2023:14.9.39.3 SR7 refusal (COBOL2049) the binder may raise on the same
    /// statement.</summary>
    private void CheckSetBooleanStatement(CobolParserCore.SetBooleanStatementContext ctx)
    {
        // ⛔ THE TOKEN IS ON THE PHRASE, AND A STATEMENT MAY CARRY SEVERAL: §2023:14.9.39.2
        // Format 4's outer `…` repeats the whole `{ condition-name-1 } … TO { TRUE | FALSE }` unit, so
        // `SET A TO TRUE B TO FALSE` writes ONE FALSE arm inside the second group. Asking the statement
        // node for FALSE_ after the phrase rule landed would have found none and let the COBOL-2002
        // introduction through unmeasured at --std 85.
        var phrases = ctx.setConditionPhrase();
        if (phrases.Any(p => p.FALSE_() is not null))
            Check(Constructs.SetConditionFalse2002, "SET condition-name TO FALSE");
        // The outer `…` itself is the 2002 addition: COBOL-85's Format 4 is `SET {condition-name-1}… TO TRUE` with no
        // ellipsis on the unit (§1985:VI.6.23.2), so a second phrase is the repetition 2002 introduced.
        // Reported once per statement, however many phrases follow the first.
        if (phrases.Length > 1)
            Check(Constructs.SetConditionRepeated2002, "a second condition-name TO TRUE phrase in one SET statement");
    }

    /// <summary>The TYPE [TO] type-name clause (ISO §2023:13.18.57 Format 1; the TYPEDEF family, §2023:13.18.58; D17) — a
    /// COBOL-2002 introduction. Fires once per written <c>TYPE</c> occurrence: the ExpandTypes clones are DataItem objects, not parse
    /// nodes, so a TYPEDEF referenced N times yields exactly N typeClause nodes. The §2023:13.18.57.3 placement SRs stay
    /// bind-time.</summary>
    private void CheckTypeClause(CobolParserCore.TypeClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.TypeClause2002, "the TYPE clause");
    }

    /// <summary>The PROPERTY clause (ISO §2023:13.18.42, OO) — a COBOL-2002 introduction. The OO property SEMANTICS
    /// are bound independently in <c>OoDataBinder.BindPropertyClauses</c> (which reads the propertyClause node
    /// directly), so the storage-clause loop does not touch it; this gate only gates the edition.</summary>
    private void CheckPropertyClause(CobolParserCore.PropertyClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.PropertyClause2002, "the PROPERTY clause");
    }

    /// <summary>A constant entry (ISO §2023:13.10 — <c>01 name CONSTANT …</c>) — a COBOL-2002 introduction.
    /// Recognition-based on the dedicated <c>constantEntryBody</c> alternative: the binder folds the entry
    /// into the compile-time constant table and produces NO DataItem (a bound-arm gate would have no node
    /// to key on), and a §2023:13.10 SR violation abandons the fold — so recognition is the drop-proof home
    /// (the TYPEDEF lesson). Fires once per written entry; the §2023:13.10 SRs stay bind-time
    /// (ConstantEntryBinder.cs, COBOL1547).</summary>
    private void CheckConstantEntryBody(CobolParserCore.ConstantEntryBodyContext ctx)
    {
        // The body has two hosts: a data description entry (through its body rule) and a report-section
        // constant entry (§2023:13.8.2) — the same entry, spelled under its own rule.
        CobolParserCore.DataNameContext? nameCtx = ctx.Parent switch
        {
            CobolParserCore.DataDescriptionBodyContext { Parent: CobolParserCore.DataDescriptionEntryContext e } => e.dataName(),
            CobolParserCore.ConstantEntryContext c => c.dataName(),
            _ => null,
        };
        string name = nameCtx?.GetText() ?? "?";
        Check(Constructs.ConstantEntry2002, $"the constant entry '{name}' (01 … CONSTANT)");
    }

    /// <summary>The CONSTANT RECORD clause (ISO §2023:13.18.15) — a COBOL-2014 introduction (a structured
    /// constant). Recognition-based like the BASED/ANY LENGTH gates: <c>DataItem.IsConstantRecord</c> is
    /// cleared by the binder on every §2023:13.16.3 SR3/SR6/SR13 shape violation, so a bound-arm home would drop
    /// the 0900 on exactly the declaration-error paths. The placement SRs stay bind-time (COBOL1549).</summary>
    private void CheckConstantRecordClause(CobolParserCore.ConstantRecordClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.ConstantRecord2014, "the CONSTANT RECORD clause");
    }

    /// <summary>The SAME AS clause (ISO §2023:13.18.49) — a COBOL-2002 introduction (the
    /// TYPEDEF-family data-description edge). Recognition-based (the typedefClause pattern): the subject's
    /// SameAs is nulled by ExpandSameAs during bind — and cleared entirely on a §2023:13.16.3 SR12
    /// composition violation — so a bound-arm gate would drop the 0900 on exactly those paths. One Check
    /// per written SAME AS clause.</summary>
    private void CheckSameAsClause(CobolParserCore.SameAsClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.SameAsClause2002, "the SAME AS clause");
    }

    /// <summary>The TYPEDEF [STRONG] clause (ISO §2023:13.18.58; D17) — a COBOL-2002 introduction (a type DECLARATION).
    /// Recognition-based, NOT bound-arm: the typedef ITEM is dropped
    /// from ConformanceForest whenever RegisterTypeDecl rejects it (unnamed/FILLER, duplicate type-name) or it
    /// binds into method LocalRoots/LinkageRoots, so a bound-arm gate would lose the 0900 on those declaration-error paths.
    /// The parse node is always present — one Check per written TYPEDEF.</summary>
    private void CheckTypedefClause(CobolParserCore.TypedefClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.TypedefDef2002, "the TYPEDEF clause");
    }

    /// <summary>An EXTERNAL type declaration (ISO §2023:13.18.22.3 SR1 "in level 1 type declarations"; §2023:13.18.58.3 SR3) —
    /// a COBOL-2023 introduction, strong or weak alike. §2002:13.14.2 SR5 and §2014:13.16.2 SR5 both read
    /// "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES, TYPEDEF, or BASED
    /// clause", so EXTERNAL and TYPEDEF in one entry is refused below 2023, whether or not the TYPEDEF is STRONG; 2023's
    /// §2023:13.16.3 SR5 drops TYPEDEF from that list and §2023:13.18.22.3 SR1 admits the type declaration. The strong
    /// form is additionally a 2023 novelty by Annex E.3.3 item 20 (E.2 item 10: "previously external items could not be
    /// strongly typed"), but the weak form is not valid in 2002 either (the sentence of §2023:13.18.58.3 SR3 is 2023's). Gate
    /// on the CO-OCCURRENCE of the EXTERNAL clause with a TYPEDEF clause on
    /// ONE dataDescriptionEntry. Recognition-based, keyed on the externalClause node (a bound-arm gate would lose the 0900
    /// whenever RegisterTypeDecl rejects the typedef). Fires once per
    /// written external type declaration.</summary>
    private void CheckExternalClause(CobolParserCore.ExternalClauseContext ctx)
    {
        if (InGatedDataEntry(ctx) && EntryHasTypedef(ctx))
            Check(Constructs.ExternalTypeDeclaration2023, "an EXTERNAL type declaration");
    }

    /// <summary>Whether the dataDescriptionEntry enclosing <paramref name="ctx"/> also carries a <c>TYPEDEF</c> clause
    /// (STRONG or not) — i.e. <paramref name="ctx"/> (an externalClause) sits on a type DECLARATION, not a plain
    /// external data item. externalClause and typedefClause are both <c>dataDescriptionClause</c> alternatives under the
    /// entry's <c>dataDescriptionClauses</c> list, so the sibling scan is over that list.</summary>
    private static bool EntryHasTypedef(Antlr4.Runtime.RuleContext ctx) =>
        EntryHasClause(ctx, c => c.typedefClause() is not null);

    /// <summary>Whether the data description entry being walked is part of the description or redefinition of an
    /// external data record (F.2 item 145's third subject). ⛔ THE RECORD, NOT THE ENTRY:
    /// §1985:VI.5.15.3 SR4 reads "The VALUE clause must not be specified in any entry which is part of the
    /// description or redefinition of an external data record", and §1985:X.4.5.3 SR3 "in any data description entry
    /// that includes, or is subordinate to an entry that includes, the EXTERNAL clause". EXTERNAL is written on a
    /// record description entry, the record's level-01 entry (§1985:X.4.5.3 SR1, SR2), so asking the VALUE clause's
    /// own entry let every subordinate entry through. The entries of a section are one flat list walked in order, so
    /// the record is the nearest level-01 or level-77 entry at or before this one: <see cref="CheckDataDescriptionEntry"/>
    /// decides it once per record and a VALUE clause reads the answer in O(1). (A backward scan of the section per
    /// VALUE clause would make the gate quadratic in the section's size at every edition.)</summary>
    private bool _inExternalRecord;

    /// <summary>The section whose level-01 records <see cref="_level01External"/> describes.</summary>
    private Antlr4.Runtime.RuleContext? _recordSection;

    /// <summary>For each level-01 record name seen so far in <see cref="_recordSection"/>, whether its nearest
    /// description is external: a level-01 REDEFINES names a record of its own section, and that record decides
    /// (§1985:VI.5.15.3 SR4's "redefinition").</summary>
    private readonly Dictionary<CobolName, bool> _level01External = [];

    private void CheckDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (!ReferenceEquals(ctx.Parent, _recordSection))
        {
            // A new section: no record of it is open yet, and its REDEFINES targets are its own records.
            _recordSection = ctx.Parent;
            _level01External.Clear();
            _inExternalRecord = false;
        }
        if (ctx.levelNumber().Value() is int level and (1 or 77))
        {
            _inExternalRecord = HasClause(ctx, c => c.externalClause() is not null)
                || (level == 1
                    && ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
                        ?.Select(c => c.redefinesClause()).FirstOrDefault(r => r is not null)
                        ?.dataReference().cobolWord() is { } redefined
                    && NameKeys.WordOf(redefined) is { } redefinedKey
                    && _level01External.TryGetValue(redefinedKey, out bool external) && external);
            if (level == 1 && ctx.dataName() is { } dataName && NameKeys.WordOf(dataName) is { } name)
                _level01External[name] = HasClause(ctx, c => c.externalClause() is not null);
        }
    }

    private static CobolParserCore.DataDescriptionEntryContext? EnclosingEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.DataDescriptionEntryContext e) return e;
        return null;
    }

    /// <summary>The one sibling scan over an entry's <c>dataDescriptionClauses</c> list.</summary>
    private static bool HasClause(CobolParserCore.DataDescriptionEntryContext e, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
        e.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()?.Any(test) ?? false;

    /// <summary>The one sibling scan over the enclosing entry's <c>dataDescriptionClauses</c> list.</summary>
    private static bool EntryHasClause(Antlr4.Runtime.RuleContext ctx, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
        EnclosingEntry(ctx) is { } e && HasClause(e, test);

    /// <summary>The report-group PRESENT WHEN clause (ISO §2023:13.18.41 Format 1) — a COBOL-2002
    /// introduction (the 2002 RW modernization; PRESENT itself is §2023:8.9-reserved "added 2002").
    /// Recognition-based: the rule is report-section-exclusive (never shared with data/screen entries), and
    /// the binder drops the condition on its own staging paths, so recognition is the drop-proof home.</summary>
    private void CheckReportPresentWhenClause(CobolParserCore.ReportPresentWhenClauseContext ctx)
    {
        Check(Constructs.ReportPresentWhen2002, "the PRESENT WHEN clause (report group description)");
    }

    /// <summary>The report-group VARYING clause (ISO §2023:13.18.64) — a COBOL-2002 introduction
    /// (the repetition-counter half of the 2002 RW modernization). Recognition-based; report-section-exclusive
    /// rule. The §2023:13.18.64.3 SRs stay bind-time (COBOL1559).</summary>
    private void CheckReportVaryingClause(CobolParserCore.ReportVaryingClauseContext ctx)
    {
        Check(Constructs.ReportVarying2002, "the VARYING clause (report group description)");
    }

    /// <summary>The 2002 COLUMN-clause forms (ISO §2023:13.18.14 Format 1): more than one operand
    /// (the SR10 "multiple COLUMN clause"), a relative PLUS operand, the COL/COLS/COLUMNS/NUMBERS/ARE
    /// spellings, or the LEFT/CENTER/RIGHT alignment phrase (§2023:13.18.14.4 GR6) — the COBOL-85
    /// form was exactly <c>COLUMN NUMBER IS integer-1</c>. ARE needs no test of its own: the grammar admits it
    /// only after COLUMNS, COLS or NUMBERS (§2023:13.18.14.3 SR4), each of which is tested. Fires at
    /// most once per written clause, naming the form that made it 2002; report-section-exclusive rule.</summary>
    private void CheckReportColumnClause(CobolParserCore.ReportColumnClauseContext ctx)
    {
        string? form = ctx.reportColumnOperand().Length > 1 ? "the multiple COLUMN clause form"
            : ctx.reportColumnOperand().Any(o => o.reportRelativeSign() is not null) ? "the relative (PLUS) COLUMN operand"
            : ctx.reportColumnAlignment() is { } aligned   // the §2023:13.18.14.4 GR6 alignment phrase
                ? $"the {aligned.GetText().ToUpperInvariant()} alignment word of the COLUMN clause"
            : (ctx.COL() ?? ctx.COLS() ?? ctx.COLUMNS() ?? ctx.NUMBERS()) is { } spelled
                ? $"the {spelled.GetText().ToUpperInvariant()} spelling of the COLUMN clause"
            : null;
        if (form is not null)
            Check(Constructs.ReportMultiColumn2002, form + " (report group description)");
    }

    /// <summary>The 2002 SOURCE-clause forms (ISO §2023:13.18.53.2): more than one operand (the SR6
    /// multi-operand form, distributed over the entry's repetitions by §2023:13.18.53.4 GR4) or the SOURCES/ARE
    /// spellings — the COBOL-85 form was exactly <c>SOURCE IS identifier-1</c>, matching the single-operand
    /// LINE and COLUMN clauses it repeats with. Fires at most once per written clause; report-section-exclusive
    /// rule, so recognition is the drop-proof home (the CheckReportColumnClause precedent).</summary>
    private void CheckReportSourceClause(CobolParserCore.ReportSourceClauseContext ctx)
    {
        if (ctx.SOURCES() is not null || ctx.ARE() is not null || ctx.reportValueOperand().Length > 1)
            Check(Constructs.ReportMultiSource2002, "the multiple SOURCE operand / SOURCES clause forms (report group description)");
        // The COBOL-85 operand is `identifier-1` alone: any other operand — an arithmetic
        // expression, a function, a literal, even a parenthesized identifier — is §2023:13.18.53.2's
        // arithmetic-expression-1, and so is the rounded phrase (§2023:13.18.53.3 SR3). The SUM clause shares the
        // operand production but not this clause's edition history, so it is not asked here.
        // A function-identifier or method invocation written as the whole operand is identifier-1, not an
        // expression (§2023:15.2; §1985:IV.4.3.8.3.3 SR3 admits an alphanumeric function wherever an identifier is):
        // whether it is the 2002 function operand depends on its category, which only the bind
        // knows, so the bound arm asks it (GateReportSourceFunctions).
        if (ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null
                                              && SoleOperand.TemporaryIdentifier(o.arithmeticExpression()) is null))
            Check(Constructs.ReportSourceExpression2002, "an arithmetic expression or function as a SOURCE operand (report group description)");
        if (ctx.roundedPhrase() is not null)
            Check(Constructs.ReportSourceRounded2002, "the ROUNDED phrase of the SOURCE clause (report group description)");
    }

    /// <summary>The word FILLER as a report group description entry's name (ISO §2023:13.18.20.3 SR3, §2023:13.18.20.4 GR1):
    /// ANSI X3.23-1985's entry is <c>level-number [data-name-1]</c>, an unnamed entry written by
    /// omitting the name, and ISO/IEC 1989:2002 Annex F.2 item 53 allows FILLER "in the report section". The data
    /// description entry's FILLER is COBOL-85 and is not asked (<c>dataDescriptionEntry</c> is another rule).
    /// Fires once per written entry; report-section-exclusive rule, so recognition is the drop-proof home.</summary>
    private void CheckReportGroupEntry(CobolParserCore.ReportGroupEntryContext ctx)
    {
        if (ctx.dataName()?.FILLER() is not null)
            Check(Constructs.ReportFiller2002, "the word FILLER as a report group description entry name");
    }

    /// <summary>The CONTROL HEADING / CONTROL FOOTING operand of the TYPE clause (ISO §2023:13.18.57.2 Format 2).
    /// §1985:XIII.3.20.2 (the TYPE clause, printed folio XIII-55) braces it, {CONTROL HEADING | CH} {data-name-1 | FINAL}, so at COBOL-85 the
    /// operand is required and OR PAGE does not exist (ISO/IEC 1989:2002 Annex F.2 item 87 adds it); the ON / FOR word
    /// is <see cref="CheckReportControlName"/>'s. Fires once per written form; report-section-exclusive rule.</summary>
    private void CheckReportGroupType(CobolParserCore.ReportGroupTypeContext ctx)
    {
        bool control = ctx.CH() is not null || ctx.CF() is not null || ctx.CONTROL() is not null;
        if (control && ctx.reportControlName() is null)
            Check(Constructs.ReportControlOperandForms2002,
                $"TYPE {WrittenSource.Of(ctx)} without its control operand (report group description)");
        if (ctx.OR() is { } orWord)
        {
            using var _ = Sink.At(orWord.Symbol);
            Check(Constructs.ReportControlOperandForms2002, "the OR PAGE phrase of TYPE CONTROL HEADING (report group description)");
        }
    }

    /// <summary>The optional word ON or FOR before a TYPE clause's control operand (ISO §2023:13.18.57.2 Format 2):
    /// §1985:XIII.3.20.2 prints the operand alone.</summary>
    private void CheckReportControlName(CobolParserCore.ReportControlNameContext ctx)
    {
        if ((ctx.ON() ?? ctx.FOR()) is { } word)
        {
            using var _ = Sink.At(word.Symbol);
            Check(Constructs.ReportControlOperandForms2002,
                $"the word {word.GetText().ToUpperInvariant()} before a TYPE clause's control operand (report group description)");
        }
        if (ctx.dataReference() is { } name)
            CheckCobol85ControlName(name, "TYPE clause's control operand (report group description)", mayBeQualified: false);
    }

    /// <summary>The CONTROL clause of a report description entry (ISO §2023:13.18.16). Its crossed spellings CONTROL ARE and
    /// CONTROLS IS are COBOL-2002: §2023:13.18.16.3 SR1 ("CONTROL and CONTROLS are synonyms") with §2023:5.3.2 lets either word
    /// stand in either alternative of the {CONTROL IS | CONTROLS ARE} brace, and §1985:XIII.3.7.2 prints the brace with no
    /// synonym rule (kb/Work PB7608). Each data-name-1 is a control name, asked by <see cref="CheckCobol85ControlName"/>.</summary>
    private void CheckReportControlClause(CobolParserCore.ReportControlClauseContext ctx)
    {
        if ((ctx.CONTROL() is not null && ctx.ARE() is not null) || (ctx.CONTROLS() is not null && ctx.IS() is not null))
            Check(Constructs.ReportControlSynonymSpellings2002,
                $"the {(ctx.CONTROL() is not null ? "CONTROL ARE" : "CONTROLS IS")} spelling of the CONTROL clause (report description)");
        foreach (var name in ctx.dataReference())
            CheckCobol85ControlName(name, "CONTROL clause operand (report description)", mayBeQualified: true);
    }

    /// <summary>⛔ THE 1985 FORM OF A CONTROL NAME, ASKED IN ONE PLACE FOR EVERY CLAUSE THAT WRITES ONE:
    /// the CONTROL clause's data-name-1, the TYPE clause's CONTROL HEADING / CONTROL FOOTING operand and the SUM
    /// clause's RESET ON operand. §1985:III.2: a 'data-name' "must not be reference-modified, subscripted, or qualified unless
    /// specifically permitted by the rules of the format". The CONTROL clause permits qualification (§1985:XIII.3.7.3 SR1,
    /// "Data-name-1 may be qualified"); the printed TYPE clause (folio XIII-55) permits nothing, its §1985:XIII.3.20.3 SR4
    /// asking only that the operand "must be specified in the CONTROL clause of the corresponding report description entry",
    /// and neither does the SUM clause (§1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the data-names specified in the
    /// CONTROL clause for this report"), so <paramref name="mayBeQualified"/> is the clause's answer. ISO/IEC 1989:2002 adds
    /// reference modification to all three (13.16.15.2 SR4, 13.16.55.2 SR10, 13.16.52.2 SR7) and qualification to the TYPE
    /// and RESET operands (13.16.55.2 SR10, 13.16.52.2 SR7; §2023:13.18.57.3 SR10 and §2023:13.18.54.3 SR8 the same). So the
    /// reference modifier and a qualifier where the clause permits none are 2002 forms, read where every reference reads them
    /// (<c>ReferenceResolver.ReadWritten</c>: a modifier on the word or on a qualifier, <c>WS-KEY OF WS-REC (1:1)</c>). A
    /// subscript is not asked: a subscripted control name is refused at every edition (COBOL1699, COBOL0899), so a 2002
    /// refusal beside it would name an edition that does not admit it either.</summary>
    private void CheckCobol85ControlName(CobolParserCore.DataReferenceContext name, string where, bool mayBeQualified)
    {
        var written = ReferenceResolver.ReadWritten(name);
        using var _ = Sink.At(name);
        if (written.IsReferenceModified)
            Check(Constructs.ReportControlReferenceModification2002, $"the reference-modified {where} {WrittenSource.Of(name)}");
        if (!mayBeQualified && written.Qualifiers.Count > 0)
            Check(Constructs.ReportControlNameQualification2002, $"the qualified {where} {WrittenSource.Of(name)}");
    }

    /// <summary>The RESET ON operand of the SUM clause (§1985:XIII.3.19.2 data-name-2), a control name asked
    /// by <see cref="CheckCobol85ControlName"/> with no qualification permitted (§1985:XIII.3.19.3 SR4 gives none). RESET ON
    /// FINAL names no data item and is not asked.</summary>
    private void CheckReportSumReset(CobolParserCore.ReportSumResetContext ctx)
    {
        if (ctx.dataReference() is { } name)
            CheckCobol85ControlName(name, "SUM clause's RESET operand (report group description)", mayBeQualified: false);
    }

    /// <summary>The '+' symbol for PLUS in a relative LINE or NEXT GROUP operand (ISO §2023:13.18.35.3 SR1, §2023:13.18.37.3
    /// SR2: "PLUS and + are synonyms"): ANSI X3.23-1985 prints the word alone and ISO/IEC 1989:2002
    /// Annex F.2 item 115 lists "PLUS or MINUS can be the symbol '+' or '-'". The ONE production
    /// <c>reportRelativeSign</c> is every relative operand's spelling, so ONE visit is every clause's
    /// gate. A COLUMN operand is not asked: its relative form is whole a 2002 introduction, gated at the clause
    /// (<c>CheckReportColumnClause</c>), and a second COBOL0900 would say the same thing twice.</summary>
    private void CheckReportRelativeSign(CobolParserCore.ReportRelativeSignContext ctx)
    {
        if (ctx.PLUS() is not null && ctx.Parent is not CobolParserCore.ReportColumnOperandContext)
            Check(Constructs.ReportPlusSymbol2002, "the '+' symbol for PLUS in a relative report operand");
    }

    /// <summary>The 2002 LINE-clause forms (ISO §2023:13.18.35 Format 1): more than one operand
    /// (the SR10 "multiple LINE clause") or the LINES/NUMBERS/ARE spellings — the COBOL-85 form was
    /// <c>LINE NUMBER IS</c> with ONE operand. Fires at most once per written clause, naming the form that made
    /// it 2002 — a single-operand <c>LINES 3</c> is reported as the LINES spelling, never as a multiple LINE
    /// clause; report-section-exclusive rule.</summary>
    private void CheckReportLineClause(CobolParserCore.ReportLineClauseContext ctx)
    {
        string? form = ctx.reportLineOperand().Length > 1 ? "the multiple LINE clause form"
            : (ctx.LINES() ?? ctx.NUMBERS() ?? ctx.ARE()) is { } spelled
                ? $"the {spelled.GetText().ToUpperInvariant()} spelling of the LINE clause"
            : null;
        if (form is not null)
            Check(Constructs.ReportMultiLine2002, form + " (report group description)");
    }

    /// <summary>A LINE operand of NEXT PAGE with no integer: §1985:XIII.3.15.2 prints
    /// <c>LINE NUMBER IS {integer-1 [ON NEXT PAGE] | PLUS integer-2}</c>, so every COBOL-85 line is established by an
    /// integer (§1985:XIII.3.15.4 GR1); ISO/IEC 1989:2002 13.16.33.1 Format 1 adds the third alternative
    /// <c>ON NEXT PAGE</c>. Fires once per written operand; report-section-exclusive rule.</summary>
    private void CheckReportLineOperand(CobolParserCore.ReportLineOperandContext ctx)
    {
        if (ctx.NEXT() is not null && ctx.integerOperand() is null)
            Check(Constructs.ReportLineNextPage2002, "a LINE operand of NEXT PAGE with no integer (report group description)");
    }

    /// <summary>The WITH RESET phrase of NEXT GROUP NEXT PAGE: §1985:XIII.3.16.2 prints
    /// <c>NEXT GROUP IS {integer-1 | PLUS integer-2 | NEXT PAGE}</c>, and ISO/IEC 1989:2002 Annex F.2 item 115 lists
    /// "WITH RESET phrase added to NEXT PAGE". Fires once per written clause.</summary>
    private void CheckReportNextGroupClause(CobolParserCore.ReportNextGroupClauseContext ctx)
    {
        if (ctx.RESET() is { } reset)
        {
            using var _ = Sink.At(reset.Symbol);
            Check(Constructs.ReportNextPageReset2002, "the WITH RESET phrase of NEXT GROUP NEXT PAGE (report group description)");
        }
    }

    /// <summary>The 2002 forms of the SUM clause. §1985:XIII.3.19.2 prints
    /// <c>{SUM {identifier-1}... [UPON {data-name-1}...]}... [RESET ON {data-name-2 | FINAL}]</c>: no OF, no ROUNDED,
    /// and an addend that is an identifier (§1985:XIII.3.19.3 SR1: "Identifier-1 must reference a numeric data item";
    /// a numeric function is not one, §1985:IV.4.3.8.3.3 SR4 confining it to an arithmetic expression). ISO/IEC
    /// 1989:2002 13.16.52.1 adds the three, and Annex F.2 item 115 lists "SUM clause has many changes". The ROUNDED
    /// phrase closes the whole clause, so it is asked here; OF and the addends are each group's
    /// (<see cref="CheckReportSumGroup"/>).</summary>
    private void CheckReportSumClause(CobolParserCore.ReportSumClauseContext ctx)
    {
        if (ctx.roundedPhrase() is { } rounded)
        {
            using var _ = Sink.At(rounded);
            Check(Constructs.ReportSumForms2002, "the ROUNDED phrase of the SUM clause (report group description)");
        }
    }

    /// <summary>The word OF after SUM, and an addend that is not an identifier (an arithmetic expression, a literal, a
    /// figurative constant or a function), in one SUM group (<see cref="CheckReportSumClause"/>
    /// carries the rule). Fires at most once per written group, naming the first 2002 form it holds.</summary>
    private void CheckReportSumGroup(CobolParserCore.ReportSumGroupContext ctx)
    {
        string? form = ctx.OF() is not null ? "the word OF after SUM"
            : ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null)
                ? "a SUM addend that is not an identifier (an arithmetic expression, literal or function)"
            : null;
        if (form is not null)
            Check(Constructs.ReportSumForms2002, form + " (report group description)");
    }

    /// <summary>The word IS of the RD CODE clause: §1985:XIII.3.6.2 prints <c>CODE literal-1</c>;
    /// ISO/IEC 1989:2002 13.16.12.1 prints <c>CODE IS {literal-1 | identifier-1}</c>. The identifier operand is its
    /// own syntax rule's refusal at COBOL-85 (COBOL2713, ReportDescriptionBinder.BindCodeClause).</summary>
    private void CheckReportCodeClause(CobolParserCore.ReportCodeClauseContext ctx)
    {
        if (ctx.IS() is { } word)
        {
            using var _ = Sink.At(word.Symbol);
            Check(Constructs.ReportCodeIs2002, "the word IS of the CODE clause (report description)");
        }
    }

    /// <summary>The page width and the omitted page limit of the RD PAGE clause. §1985:XIII.3.8.2
    /// prints <c>PAGE [LIMIT IS | LIMITS ARE] integer-1 [LINE | LINES]</c> and its phrases: integer-1 is required and
    /// there is no width; ISO/IEC 1989:2002 13.16.37.1 adds <c>integer-2 {COLS | COLUMNS}</c>, and its SR2 lets either
    /// integer stand alone. Only PAGE is underlined in the 1985 bracket (the PDF page rendered), so <c>PAGE IS 20</c> and
    /// <c>PAGE LIMIT 20</c> are COBOL-85 and are not asked. The phrases are
    /// <see cref="CheckReportPageSubclause"/>'s.</summary>
    private void CheckReportPageClause(CobolParserCore.ReportPageClauseContext ctx)
    {
        if (ctx.reportPageWidth() is { } width)
        {
            using var _ = Sink.At(width);
            Check(Constructs.ReportPageForms2002, (ctx.integerOperand() is null
                ? "the PAGE clause without its page limit" : "the page width (COLS or COLUMNS) of the PAGE clause")
                + " (report description)");
        }
    }

    /// <summary>The 2002 forms of a PAGE clause phrase: §1985:XIII.3.8.2 prints
    /// <c>[HEADING integer-2] [FIRST DETAIL integer-3] [LAST DETAIL integer-4] [FOOTING integer-5]</c>, with no LAST
    /// CONTROL HEADING phrase, no DE or CH abbreviation and no IS before the integer; ISO/IEC 1989:2002 13.16.37.1 adds
    /// the three, its SR1 "FIRST DE is synonymous with FIRST DETAIL, LAST CH is synonymous with LAST CONTROL HEADING".
    /// Fires at most once per written phrase, naming the first 2002 form it holds.</summary>
    private void CheckReportPageSubclause(CobolParserCore.ReportPageSubclauseContext ctx)
    {
        string? form = (ctx.CONTROL() ?? ctx.CH()) is not null ? "the LAST CONTROL HEADING phrase"
            : ctx.DE() is not null ? "the DE abbreviation of DETAIL"
            : ctx.IS() is not null ? "the word IS before a phrase's integer"
            : null;
        if (form is not null)
            Check(Constructs.ReportPageForms2002, form + " of the PAGE clause (report description)");
    }

    /// <summary>Whether <paramref name="ctx"/> (a data-description clause) sits inside a real
    /// <c>dataDescriptionEntry</c> whose level is NEITHER 66 nor 88 — i.e. exactly the entries the binder routes
    /// through <c>DataBinder.BindEntry</c>'s storage-clause loop. It excludes two families:
    /// (1) a level-66 RENAMES / level-88 condition-name entry, which <c>BindEntries</c> intercepts BEFORE the
    /// clause loop (<c>lvl is 66 or 88</c> → continue), so a clause mis-attached to one is not gated; and (2) a report-group
    /// or screen-section entry, which reuse the
    /// SHARED <c>occursClause</c> rule (CobolReportWriter.g4 / CobolScreen.g4) but are bound by neither BindEntry
    /// nor <c>OdoBindOccursSpec</c> (report groups → COBOL0899; screen sections are unbound), so a bare tree walk would
    /// over-fire OCCURS DYNAMIC there. A POSITIVE "inside a gated data entry" test reproduces the binder's
    /// exact reach; the four data-only clauses (BASED/TYPE/PROPERTY/TYPEDEF, never shared with report/screen)
    /// always satisfy it.</summary>
    private static bool InGatedDataEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.DataDescriptionEntryContext e)
                return e.levelNumber().Value() is not (66 or 88);   // the value, as the binder reads it: `088` is a condition-name to both
        return false;   // no dataDescriptionEntry ancestor — a report-group / screen-section clause
    }

    /// <summary>A class definition (CLASS-ID compilation unit, ISO §2023:11.2/§2023:11.3) — a COBOL-2002 introduction. The
    /// where-string embeds the class-name (<c>className(0)</c> — the
    /// class's own name, not an INHERITS base).</summary>
    private void CheckClassDefinition(CobolParserCore.ClassDefinitionContext ctx)
    {
        Check(Constructs.ClassDefinition2002,
            $"class definition '{ctx.classIdParagraph().className(0).GetText()}' (CLASS-ID compilation unit)");
    }

    /// <summary>An interface definition (INTERFACE-ID compilation unit, ISO §2023:11.5/§2023:11.6) — a COBOL-2002
    /// introduction. The where-string embeds <c>interfaceName(0)</c> (the interface's own name).</summary>
    private void CheckInterfaceDefinition(CobolParserCore.InterfaceDefinitionContext ctx)
    {
        Check(Constructs.InterfaceDefinition2002,
            $"interface definition '{ctx.interfaceName(0).GetText()}' (INTERFACE-ID compilation unit)");
    }

    /// <summary>The OCCURS DYNAMIC clause (a dynamic-capacity table, ISO §2023:13.18.38 Format 4; data-model D9) — a
    /// COBOL-2014 introduction. Gated on the DYNAMIC alternative of the shared <c>occursClause</c> rule (matching
    /// <c>OdoBindOccursSpec</c>'s <c>occ.DYNAMIC()</c> test), once per source clause; a fixed / Format-2 OCCURS is
    /// untouched. The <see cref="InGatedDataEntry"/> guard restricts firing to a DATA-description entry — the sole reach of
    /// <c>OdoBindOccursSpec</c> (called only from <c>BindEntry</c>): the same <c>occursClause</c>
    /// rule ALSO appears in report-group and screen-section entries, so a bare tree walk would over-fire there.</summary>
    private void CheckOccursClause(CobolParserCore.OccursClauseContext ctx)
    {
        if (ctx.DYNAMIC() is not null && InGatedDataEntry(ctx))
            Check(Constructs.OccursDynamic2014, "the OCCURS DYNAMIC clause");
        // The report-writer format (ISO §2023:13.18.38 format 3) is a COBOL-2002 introduction — the COBOL-85 report
        // group description entry had NO OCCURS clause, which is why its whole repeating-entry family
        // (multiple LINE/COLUMN, VARYING, PRESENT WHEN) gates at 2002 beside it. The shared `occursClause`
        // rule serves data, report-group and screen entries alike, so the check keys on the ANCESTOR rather than on any clause token.
        if (InReportGroupEntry(ctx))
            Check(Constructs.ReportOccurs2002, "the OCCURS clause (report group description)");
    }

    /// <summary>True when <paramref name="ctx"/> sits inside a REPORT GROUP description entry (ISO §2023:13.15) —
    /// the ancestor test the shared <c>occursClause</c> rule needs to tell a repeating report entry from a
    /// data-division or screen-section table.</summary>
    private static bool InReportGroupEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.ReportGroupEntryContext) return true;
        return false;
    }

    /// <summary>The SELECT … SHARING clause (ISO §2023:12.4.5.15) — a COBOL-2002 introduction. Its OPEN-statement twin
    /// (same constructId, the "OPEN SHARING phrase" where-string) already gates from <see cref="CheckOpenStatement"/>;
    /// both fire parse-arm.</summary>
    private void CheckSharingClause(CobolParserCore.SharingClauseContext ctx) =>
        Check(Constructs.FileSharingClause2002, "the SHARING clause");

    /// <summary>The SELECT … LOCK MODE clause (ISO §2023:12.4.5.9) — a COBOL-2002 introduction. The §2023:12.4.5.9.3 SR2
    /// (WITH LOCK ON MULTIPLE RECORDS vs sequential) validation stays in the binder; this gate only names the edition.</summary>
    private void CheckLockModeClause(CobolParserCore.LockModeClauseContext ctx) =>
        Check(Constructs.LockModeClause2002, "the LOCK MODE clause");

    /// <summary>The file-control COLLATING SEQUENCE clause (ISO §2023:12.4.5.7 — programmable INDEXED record-key
    /// collating) — a COBOL-2002 introduction. Parses at all editions (superset); this gate names the edition
    /// below 2002. Recognition-fire on the clause's presence, drop-proof on a SELECT error.</summary>
    private void CheckFileCollatingSequenceClause(CobolParserCore.FileCollatingSequenceClauseContext ctx) =>
        Check(Constructs.FileCollatingClause2002, "the file COLLATING SEQUENCE clause");

    /// <summary>The USING phrase of the ASSIGN clause (ISO §2023:12.4.5.3 GR3b — dynamic file assignment, §2023:9.1.21) —
    /// a COBOL-2002 introduction, on BOTH arms of <c>assignClause</c>: the <c>TO … USING data-name-1</c> tail and
    /// the bare <c>ASSIGN USING data-name-1</c>. One token test covers both, because USING is the only token the
    /// two arms share past ASSIGN and no other file-control rule spells it.
    /// <para>THE EDGE IS QUOTED (the construct catalogue <c>assign-using-2002</c> and VCR row 7.27
    /// carry the quotations): §1985:VII.2.3.4 GR3 associates the file with "a storage medium referenced by
    /// implementor-name-1 or literal-1" only; §2002:12.3.4.3 GR3b adds the USING phrase, and §2002:F.2 item 119
    /// states the change. Recognition-fire on the clause, so a SELECT that also fails to bind still names its edition.</para></summary>
    private void CheckAssignClause(CobolParserCore.AssignClauseContext ctx)
    {
        if (ctx.USING() is not null)
            Check(Constructs.AssignUsing2002, "the USING phrase of the ASSIGN clause");
    }

    /// <summary>The LINE SEQUENTIAL phrase of the ORGANIZATION clause (ISO §2023:12.4.5.10.3 GR2: "The LINE
    /// SEQUENTIAL phrase specifies that the file organization is line sequential") — a COBOL-2023 introduction.
    /// <para>THE EDITION IS DERIVED, NOT INHERITED. The Foreword's list of the main changes
    /// this third edition makes over ISO/IEC 1989:2014 names "Line Sequential file organization" outright, so
    /// — unlike its 85↔2002 neighbours in this block — the introducing edition needs no older standard; Annex E
    /// happens to carry no item for it. §2023:9.1.7.2 is why it is a PHRASE and not a fourth organization: §2023:9.1.6
    /// still names exactly three organizations and §2023:9.1.7.2 splits the SEQUENTIAL one into its record- and
    /// line- delimited types, which is the {LINE|RECORD} inner choice of the §2023:12.4.5.10.2 general format.
    /// The clause parses at every edition (the grammar is the 2023 superset); this gate names the edition below
    /// 2023. Recognition-fire on the clause's presence, so a SELECT that ALSO fails to bind still names its
    /// edition instead of dropping the 0900 with the discarded FileModel.</para>
    /// <para>The OTHER half of that 2023 inner choice gates HERE too, from the same token test:
    /// the written-out `RECORD` of `RECORD SEQUENTIAL`. RECORD is an OPTIONAL word (rendered §2023:12.4.5.10.2 —
    /// not underlined; §2023:5.2.3), so the grammar writes the arm `RECORD? SEQUENTIAL` and only the RECORD token's
    /// presence is the 2023 spelling; bare `SEQUENTIAL` is the same alternative and stays legal at every edition
    /// (§2023:12.4.5.10.3 GR6 — the absent clause implies it).</para></summary>
    private void CheckOrganizationClause(CobolParserCore.OrganizationClauseContext ctx)
    {
        var type = ctx.organizationType();
        if (type?.LINE() is not null)
            Check(Constructs.FileOrganizationLineSequential2023,
                "the LINE SEQUENTIAL phrase of the ORGANIZATION clause");
        else if (type?.RECORD() is not null)
            Check(Constructs.FileOrganizationRecordSequential2023,
                "the RECORD SEQUENTIAL phrase of the ORGANIZATION clause");
    }

    /// <summary>The SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause (ISO §2023:12.4.5.6.2) — a COBOL-2023
    /// addition (Introduction p.27 / Annex E.3.3 item 42). Parses at all editions (superset); this gate names
    /// the edition below 2023. Recognition-fire on the dedicated phrase rule.</summary>
    private void CheckAlternateKeySuppressWhen(CobolParserCore.AlternateKeySuppressWhenContext ctx) =>
        Check(Constructs.AlternateKeySuppressWhen2023, "the SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause");

    /// <summary>The SOURCE phrase of the RECORD KEY and ALTERNATE RECORD KEY clauses (ISO §2023:12.4.5.12.2 /
    /// §2023:12.4.5.6.2) — a COBOL-2002 introduction, quoted: §1985:IX.2.7.2 prints <c>RECORD KEY IS data-name-1</c>
    /// only and §2002:F.2 item 110 states the change (VCR row 7.36). ONE arm for both
    /// clauses: they share the one grammar rule, so neither can be gated without the other (kb/Work PB1099).</summary>
    private void CheckRecordKeySourcePhrase(CobolParserCore.RecordKeySourcePhraseContext ctx) =>
        Check(Constructs.RecordKeySource2002, "the SOURCE phrase of the RECORD KEY or ALTERNATE RECORD KEY clause");

    /// <summary>ALPHABET … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — a COBOL-2002 introduction; the base ALPHABET
    /// clause is version-invariant. One of the three SPECIAL-NAMES FOR-phrase sites (all one constructId +
    /// where-string), gated once per clause on the FOR phrase's presence at its ISO position between the name
    /// and IS (a trailing FOR phrase is refused at every edition by ClosedFormatPass).
    /// The UCS-4/UTF-8/UTF-16 coded-set phrases (§2023:12.3.7.2, the FOR NATIONAL branch) are §2023:8.9
    /// CONTEXT-SENSITIVE words, read by codedCharacterSetWord there and as a plain entry in the other branch (which the binder
    /// refuses from 2002), and gated in both as their own 2002 introduction (alphabet-national-2002).</summary>
    private void CheckAlphabetClause(CobolParserCore.AlphabetClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
        if (ctx.alphabetDefinition() is { } def
            && (def.codedCharacterSetWord() ?? (def.alphabetEntry() is [{ ChildCount: 1 } entry] ? entry.GetChild(0) : null)) is { } w
            && _cobolWords.Resolve(w.GetText()) is "UCS-4" or "UTF-8" or "UTF-16")
            Check(Constructs.AlphabetNational2002, $"the ALPHABET {w.GetText().ToUpperInvariant()} phrase");
        // `IS LOCALE [locale-name-2]` (§2023:12.3.7.2, either branch) — the locale facility's collating sequence, a 2002
        // introduction (Annex A.4.9 item 10). The grammar recognizes the phrase at every edition as
        // its own rule (alphabetLocalePhrase — LOCALE is its formatWord keyword), which the binder reads too.
        if (ctx.alphabetDefinition()?.alphabetLocalePhrase() is not null)
            Check(Constructs.AlphabetLocale2002, "the ALPHABET LOCALE phrase");
    }

    private void CheckDynamicLengthStructureClause(CobolParserCore.DynamicLengthStructureClauseContext ctx)
    {
        // The SPECIAL-NAMES DYNAMIC LENGTH STRUCTURE clause (ISO §2023:12.3.7.2) — a COBOL-2014
        // introduction with the DYNAMIC LENGTH clause it serves. Gated on RECOGNITION: DYNAMIC is reserved at
        // every edition, so the clause parses at all four and the sub-2014 answer is this explanatory
        // introduction diagnostic, not a parse error.
        Check(Constructs.DynamicLengthStructure2014, "the DYNAMIC LENGTH STRUCTURE clause");
    }

    /// <summary>The SPECIAL-NAMES ORDER TABLE clause (ISO §2023:12.3.7.2 — the cultural ordering table
    /// STANDARD-COMPARE names, §2023:12.3.7.4 GR17): a 2002 introduction, gated on recognition.
    /// <para>⚠ The grammar recognizes the clause at EVERY edition (unlike the LOCALE clause's edition-gated
    /// predicate — TABLE is reserved at all four, so ORDER + TABLE has no competing '85 reading), which is
    /// precisely what makes this gate reachable below 2002: the answer there is this explanatory
    /// introduction diagnostic rather than a parse error at the word TABLE.</para></summary>
    private void CheckOrderTableClause(CobolParserCore.OrderTableClauseContext ctx)
    {
        Check(Constructs.OrderTable2002, "the ORDER TABLE clause");
    }

    /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION clause (ISO §2023:12.3.6.2 — Annex A.4.9 item 7
    /// T5): a 2002 introduction, gated on recognition (the clause parses at every edition — CLASSIFICATION is a
    /// context-sensitive word matched by text).</summary>
    private void CheckCharacterClassificationClause(CobolParserCore.CharacterClassificationClauseContext ctx)
    {
        Check(Constructs.CharacterClassification2002, "the OBJECT-COMPUTER CHARACTER CLASSIFICATION clause");
    }

    /// <summary>The SPECIAL-NAMES LOCALE clause (ISO §2023:12.3.7.2 — the locale facility's declaration, Annex A.4.9 item
    /// 10 T1): a 2002 introduction, gated on recognition. The grammar recognizes the clause by SHAPE at
    /// every edition (the '85 switch shapes are excluded by its predicate), so below 2002 the answer is this
    /// explanatory introduction diagnostic rather than a parse error at the clause's own literal.</summary>
    private void CheckLocaleClause(CobolParserCore.LocaleClauseContext ctx)
    {
        Check(Constructs.SpecialNamesLocale2002, "the SPECIAL-NAMES LOCALE clause");
    }

    /// <summary>SET LOCALE … (ISO §2023:14.9.39 Format 11) / SET … TO LOCALE … (Format 12) — the locale facility's statements
    /// (Annex A.4.9 item 9 T1), 2002 introductions gated on recognition. The two formats share one parse
    /// rule; the words' POSITION tells them apart (format 12's LOCALE follows the identifier and TO).</summary>
    private void CheckSetLocaleStatement(CobolParserCore.SetLocaleStatementContext ctx)
    {
        bool save = ctx.setLocaleSource() is null;   // F12 has no Format-11 TO operand
        Check(save ? Constructs.SetSaveLocale2002 : Constructs.SetLocale2002,
            save ? $"SET … TO LOCALE (save-locale, {Edition.CiteFrom2002("§2002:14.8.35 Format 11", "§2023:14.9.39 Format 12", y2014: "§2014:14.9.35 Format 12")})"
                 : $"SET LOCALE (set-locale, {Edition.CiteFrom2002("§2002:14.8.35 Format 10", "§2023:14.9.39 Format 11", y2014: "§2014:14.9.35 Format 11")})");
    }

    /// <summary>PROGRAM COLLATING SEQUENCE's national surface (ISO §2023:12.3.6.2) — alphabet-name-2 of the
    /// two-name IS form and the FOR ALPHANUMERIC/FOR NATIONAL forms are 2002 introductions (the 85 format is
    /// the single-name IS form); one gate per clause on recognition.</summary>
    private void CheckProgramCollatingSequenceClause(CobolParserCore.ProgramCollatingSequenceClauseContext ctx)
    {
        if (ctx.collatingForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
            Check(Constructs.ProgramCollatingNational2002,
                "the PROGRAM COLLATING SEQUENCE alphabet-name-2 / FOR ALPHANUMERIC/NATIONAL forms");
    }

    /// <summary>A program or function source unit WITHOUT the IDENTIFICATION DIVISION header (ISO §2023:11.2.1 prints
    /// `[ IDENTIFICATION DIVISION. ]` in brackets): a 2002 relaxation — X3.23-1985 required the header.
    /// The class, factory, object, interface and method units reach the same optional header through
    /// their own rules (Core/CobolOO.g4), whose units are themselves 2002 introductions gated elsewhere.</summary>
    private void CheckIdentificationDivision(CobolParserCore.IdentificationDivisionContext ctx)
    {
        if (ctx.IDENTIFICATION() is null)
            Check(Constructs.IdentificationHeaderOptional2002, "a source unit without the IDENTIFICATION DIVISION header");
    }

    /// <summary>An INPUT-OUTPUT SECTION with no file-control-entry: the section without FILE-CONTROL and the
    /// paragraph without an entry are ISO/IEC 1989:2002's brackets (§2023:12.4.2, §2023:12.4.4.2); X3.23-1985 prints FILE-CONTROL
    /// unbracketed and its entry in braces (§1985:IV.6.2.3.1, §1985:VII.2.2.2). Fires once per written section.</summary>
    private void CheckInputOutputSection(CobolParserCore.InputOutputSectionContext ctx)
    {
        if (ctx.fileControlParagraph() is not { } fileControl || fileControl.fileControlClauseGroup().Length == 0)
            Check(Constructs.FileControlEntryOptional2002, "an INPUT-OUTPUT SECTION with no file-control-entry");
    }

    /// <summary>The REPOSITORY paragraph is 2002's (§2023:12.3.8); every entry kind is gated by <see cref="CheckRepositoryEntry"/>, so
    /// the header alone is asked only when it writes no entry, the one shape no entry gate sees.</summary>
    private void CheckRepositoryParagraph(CobolParserCore.RepositoryParagraphContext ctx)
    {
        if (ctx.repositoryEntry().Length == 0)
            Check(Constructs.RepositoryParagraph2002, "the REPOSITORY paragraph");
    }

    /// <summary>OBJECT-COMPUTER clauses WITHOUT computer-name-1 (ISO §2023:12.3.6.2 — the name is optional and the
    /// clauses may follow the period directly): a 2002 relaxation — X3.23-1985 hung MEMORY SIZE / PROGRAM COLLATING
    /// SEQUENCE / SEGMENT-LIMIT off a REQUIRED computer-name. The empty paragraph is legal at every
    /// edition; only a clause without a name is gated. CHARACTER CLASSIFICATION itself BINDS
    /// (the A.4.9 locale module is implemented).
    /// <para>⛔ THE ERROR PRODUCTION IS NO CLAUSE. A residue run the format does not print
    /// (<c>OBJECT-COMPUTER. "LIT".</c>) parses as an <c>objectComputerClause</c> whose one child is
    /// <c>unrecognizedClause</c>, which ClosedFormatPass refuses by name; counting it here added a false
    /// "clause without computer-name-1" at 85 for a paragraph that writes no clause at all.</para></summary>
    private void CheckObjectComputerParagraph(CobolParserCore.ObjectComputerParagraphContext ctx)
    {
        if (ctx.computerName() is null && ctx.objectComputerClause().Any(c => c.unrecognizedClause() is null))
            Check(Constructs.ComputerNameOptional2002, "an OBJECT-COMPUTER clause without computer-name-1");
        CheckComputerName(ctx.computerName(), "OBJECT-COMPUTER");
        CheckLonePeriod(ctx, "OBJECT-COMPUTER");
    }

    /// <summary>SOURCE-COMPUTER followed by a second period and no entry; see <see cref="CheckLonePeriod"/>.
    /// <para>The WITH DEBUGGING MODE clause WITHOUT computer-name-1 is the OBJECT-COMPUTER clauses' 2002 relaxation:
    /// §1985:VI.4.3.2 prints <c>[ computer-name [ WITH DEBUGGING MODE ] . ]</c>, the clause inside the name's bracket,
    /// and §2002:12.2.4.1 two independent brackets. The clause's own obsolete/removed gate is
    /// <see cref="CheckDebuggingModeClause"/>.</para></summary>
    private void CheckSourceComputerParagraph(CobolParserCore.SourceComputerParagraphContext ctx)
    {
        if (ctx.computerName() is null && ctx.debuggingModeClause() is not null)
            Check(Constructs.ComputerNameOptional2002, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause without computer-name-1");
        CheckComputerName(ctx.computerName(), "SOURCE-COMPUTER");
        CheckLonePeriod(ctx, "SOURCE-COMPUTER");
    }

    /// <summary>⛔ §1985:IV.4.2.2.1.2 — AT COBOL-85 A COMPUTER-NAME IS NO IMPLEMENTOR-NAME (COBOL7624). "Computer-name is
    /// a system-name." (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), and the three types of system-name, computer-name, implementor-name and
    /// language-name, "form disjoint sets; a given system-name may belong to one and only one of them". This implementation's
    /// computer-names are every well-formed system-name (DOC-A.1-198) but its implementor-names, which are every name it specifies
    /// at any position, read from the ONE registry of them (<see cref="ImplementorNameRegistry"/>): the SPECIAL-NAMES
    /// device-, feature- and switch-names, the ALPHABET code-names (X3.23-1985's implementor-name-2 of the ALPHABET clause), the
    /// ASSIGN device classes and the RECORD DELIMITER names. It specifies no language-name (§1985:VI.6.12.3 SR1: the ENTER
    /// statement is not provided), so no word is refused as one. The rule is 1985's alone: §2002:8.3.1.1.2 and
    /// §2023:8.3.2.3.1 keep the disjointness for device-name, feature-name and switch-name, and computer-name is not among them.</summary>
    private void CheckComputerName(CobolParserCore.ComputerNameContext? name, string paragraph)
    {
        if (!Edition.ComputerNameIsInADisjointSet || name is null) return;
        string word = name.GetText();
        if (ImplementorNameRegistry.Lookup(word) is not { } row) return;
        using var _ = Sink.At(name);
        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.ComputerNameIsImplementorName.Code, DiagnosticSeverity.Error,
            DiagnosticCatalog.ComputerNameIsImplementorName.Id,
            $"the {paragraph} computer-name {CobolNames.UpperFold(word)} is one of this implementation's implementor-names ({row.Description})"
            + " — §1985:IV.4.2.2.1.2: \"Within a given implementation these three types of system-names form disjoint "
            + "sets; a given system-name may belong to one and only one of them.\"", CobolNames.UpperFold(word),
            DiagnosticCatalog.ComputerNameIsImplementorName.IsoSection));
    }

    /// <summary>The second separator period of a SOURCE-COMPUTER or OBJECT-COMPUTER paragraph that writes no entry: the 1985
    /// formats (§1985:VI.4.3.2, §1985:VI.4.4.2) print it inside the bracket that holds an unbracketed computer-name, and the 2002
    /// formats print it outside, with a syntax rule letting it go when nothing is written. The 1985 SPECIAL-NAMES and I-O-CONTROL
    /// formats (§1985:VI.4.5.2, §1985:VII.2.10.2) bracket every clause inside the bracket that holds the period, so the period
    /// alone is a spelling of them (§1985:IV.2.1.4) and is not gated. Read through
    /// the one reader, <see cref="ParagraphPeriods.LonePeriods"/>.</summary>
    private void CheckLonePeriod(Antlr4.Runtime.ParserRuleContext paragraph, string name)
    {
        if (ParagraphPeriods.LonePeriods(paragraph) is not [var period, ..]) return;
        using var _ = Sink.At(period.Symbol);
        Check(Constructs.ConfigurationParagraphLonePeriod2002, $"{name} followed by a second separator period and no entry");
    }

    /// <summary>CLASS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — the second SPECIAL-NAMES FOR-phrase site.
    /// <para>⛔ THE GATE TESTS THE SUBRULE, NEVER THE WORD. It does not read <c>ctx.FOR()</c>,
    /// because FOR is an OPTIONAL WORD in this format (folio 290 rules ALPHANUMERIC and NATIONAL and nothing
    /// else): the moment the grammar let the user omit it, a word-keyed gate would have stopped firing and
    /// `CLASS X IS "0" NATIONAL` would have compiled silently at COBOL-85. All three sites share
    /// <c>specialNamesForPhrase</c> and all three ask the same question of it.</para></summary>
    private void CheckClassDefinitionClause(CobolParserCore.ClassDefinitionClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
        // §1985:VI.4.5.2 prints no IN phrase for CLASS, and §1985:VI.4.5.4 GR10 takes a numeric literal as "The ordinal
        // number of a character within the native character set"; the 2002 phrase changes the class's members, so it
        // is refused below 2002 rather than read.
        if (ctx.IN() is { } inWord)
        {
            using var _ = Sink.At(inWord.Symbol);
            Check(Constructs.ClassClauseInAlphabet2002, "the IN alphabet-name phrase of the CLASS clause");
        }
    }

    /// <summary>SYMBOLIC CHARACTERS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — the third SPECIAL-NAMES FOR-phrase
    /// site, keyed on the shared subrule for the reason spelled out on <see cref="CheckClassDefinitionClause"/>.
    /// The base SYMBOLIC CHARACTERS clause stays accepted-inert.</summary>
    private void CheckSymbolicCharactersClause(CobolParserCore.SymbolicCharactersClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
    }

    /// <summary>The FD FORMAT clause (ISO §2023:13.18.24; ISO/IEC 1989:2002 §13.16.22) — a COBOL-2002 introduction: §2023:8.9 reserves FORMAT
    /// from 2002, and at COBOL-85 the word is a user-defined name. Parse-arm: the clause is recognised at the file description entry and
    /// its syntax rules are the binder's (<c>ResolveRecordFormatPass</c>).</summary>
    private void CheckFormatClause(CobolParserCore.FormatClauseContext ctx)
    {
        Check(Constructs.FormatClause2002, "the FORMAT clause");
    }

    /// <summary>The SELECT WHEN clause of a record description entry (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) — a COBOL-2002
    /// introduction. The level screen (SR1) and SR2 - SR6 are the binder's.</summary>
    private void CheckSelectWhenClause(CobolParserCore.SelectWhenClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.SelectWhenClause2002, "the SELECT WHEN clause");
    }

    /// <summary>The FD CODE-SET clause's NATIONAL half (ISO §2023:13.18.13.2) — alphabet-name-2 and the
    /// FOR phrases entered at 2002 with the national repertoire; the '85 format was the single-name IS form.</summary>
    private void CheckCodeSetClause(CobolParserCore.CodeSetClauseContext ctx)
    {
        if (ctx.codeSetForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
            Check(Constructs.CodeSetNational2002, "the CODE-SET national phrases (alphabet-name-2 / FOR)");
    }

    /// <summary>PROCEDURE DIVISION … RETURNING (ISO §2023:14.2) — a COBOL-2002 introduction. Gated only OUTSIDE a method
    /// (the shared procedureDivision rule serves both, but CallBindLinkage runs for program units only; a method's RETURNING
    /// binds through OoDataBinder.BindMethodData, ungated). §2023:14.2.3 GR6/SR1 stay bind-time.</summary>
    private void CheckReturningClause(CobolParserCore.ReturningClauseContext ctx)
    {
        if (!InMethodDefinition(ctx))
            Check(Constructs.ProcedureReturning2002, "the PROCEDURE DIVISION RETURNING phrase");
    }

    /// <summary>PROCEDURE DIVISION … RAISING (ISO §2023:14.2.2) — a COBOL-2002 introduction. Same program-only scope as
    /// RETURNING; the RAISING clause's EC semantics stay in StatementBinder.Exceptions.</summary>
    private void CheckRaisingClause(CobolParserCore.RaisingClauseContext ctx)
    {
        if (!InMethodDefinition(ctx))
            Check(Constructs.ProcedureRaising2002, "the PROCEDURE DIVISION RAISING phrase");
    }

    /// <summary>PROCEDURE DIVISION USING … BY VALUE (ISO §2023:14.2.2 using-phrase :23641) — a COBOL-2002
    /// introduction, the header-side twin of <see cref="Constructs.CallByValue2002"/> (one-construct-one-gate:
    /// §2023:14.2 header vs §2023:14.9.4 statement). Fires on RECOGNITION, once per BY VALUE parameter phrase, in
    /// programs, functions, AND methods alike (a method-header occurrence below 2002 is already inside the
    /// gated class construct — the extra where-string only sharpens the report). The §2023:14.2.2 SR2 class
    /// restriction and the §2023:14.2.3 GR10 value-copy semantics stay bind-time (LinkageBinder.CallBindLinkage).</summary>
    private void CheckUsingByValue(CobolParserCore.UsingByValueContext ctx)
    {
        Check(Constructs.PdHeaderByValue2002, "the PROCEDURE DIVISION USING BY VALUE phrase");
    }

    /// <summary>The LOCAL-STORAGE SECTION (ISO §2023:13.6 — automatic data) — a COBOL-2002 introduction. Fires on
    /// RECOGNITION wherever the shared <c>dataDivision</c> rule carries it (programs, functions, AND methods
    /// alike — a method occurrence below 2002 is already inside the gated class construct; the extra 0900 only
    /// sharpens the report, the CheckUsingByValue posture). The §2023:13.6.4 GR1 activation-state semantics
    /// (automatic data — initial state on every activation, §2023:14.6.2.3.2) stay bind/emit-time
    /// (<c>ForestSlice.LocalStorageRoots</c>).</summary>
    private void CheckLocalStorageSection(CobolParserCore.LocalStorageSectionContext ctx)
    {
        Check(Constructs.LocalStorageSection2002, "the LOCAL-STORAGE SECTION");
    }

    /// <summary>The SCREEN SECTION (ISO §2023:13.9; §2002:13.8), a COBOL-2002 introduction. A screen description entry has no
    /// other context, so this one gate answers for every entry and clause of the section: below 2002 the binder binds none of
    /// them and the walk does not enter them.</summary>
    private Descent CheckScreenSection(CobolParserCore.ScreenSectionContext ctx)
    {
        Check(Constructs.ScreenSection2002, "the SCREEN SECTION");
        return ConstructRegistry.GateErrorCodeAt(Edition, Constructs.ScreenSection2002) is null ? Descent.Children : Descent.None;
    }

    /// <summary>A REPOSITORY CLASS / INTERFACE / PROPERTY / PROGRAM specifier (ISO §2023:12.3.8) — each a COBOL-2002
    /// introduction. Parse-arm (recognition): the entry is one <c>repositoryEntry</c> node, mirroring the binder's
    /// PROPERTY→PROGRAM→INTERFACE→CLASS <c>else if</c> order and its name-embedding where-strings. The
    /// FUNCTION-intrinsic alternatives are version-invariant (ungated). A CLASS reads the paragraph for each of its halves;
    /// the parse node is one, and so is the report. The
    /// property and program-prototype NAMES still register for reference resolution in <c>DataBinder</c>.</summary>
    private void CheckRepositoryEntry(CobolParserCore.RepositoryEntryContext ctx)
    {
        if (ctx.PROPERTY() is not null && ctx.propertyName() is { } pn)
            Check(Constructs.RepositoryProperty2002, $"REPOSITORY PROPERTY '{pn.GetText()}'");
        // §2023:12.3.8.2's program-specifier — the ONE surface that declares a program-prototype-name.
        // The whole program-prototype facility is 2002 (the '85 CALL general format has Format 1 only), so the
        // declaration gate and the Format-2 CALL / prototype CANCEL gates all key on the same edition.
        else if (ctx.PROGRAM() is not null && ctx.programPrototypeName() is { } ppn)
            Check(Constructs.RepositoryProgram2002, $"REPOSITORY PROGRAM '{ppn.GetText()}'");
        else if (ctx.INTERFACE() is not null && ctx.interfaceName() is { } ifn)
            Check(Constructs.RepositoryInterface2002, $"REPOSITORY INTERFACE '{ifn.GetText()}'");
        else if (ctx.CLASS() is not null && ctx.className() is { } cn)
            Check(Constructs.RepositoryClass2002, $"REPOSITORY CLASS '{cn.GetText()}'");
        // §2023:12.3.8.2's intrinsic-function-specifier (`FUNCTION ALL INTRINSIC`, `FUNCTION name … INTRINSIC`) and
        // user-defined-function-specifier (`FUNCTION name [AS literal-5]`): the three FUNCTION alternatives are one
        // specifier family and one 2002 introduction. It is the declaration §2023:8.4.3.2.3 SR2 requires
        // before a function-identifier may omit the word FUNCTION, so an '85 program cannot write the omitted form.
        else if (ctx.FUNCTION() is not null)
            Check(Constructs.RepositoryFunction2002, ctx.ALL() is not null
                ? "REPOSITORY FUNCTION ALL INTRINSIC"
                : $"REPOSITORY FUNCTION {string.Join(' ', ctx.functionName().Select(f => f.GetText()))}");
    }

    /// <summary>UNLOCK (ISO §2023:14.9.47) — a COBOL-2002 introduction.</summary>
    private void CheckUnlockStatement(CobolParserCore.UnlockStatementContext ctx) =>
        Check(Constructs.UnlockStatement2002, "the UNLOCK statement");

    /// <summary>FREE (ISO §2023:14.9.15) — a COBOL-2002 introduction (one Check for the whole pointer list).</summary>
    private void CheckFreeStatement(CobolParserCore.FreeStatementContext ctx) =>
        Check(Constructs.Free2002, "the FREE statement");

    /// <summary>ALTER (ISO §2023:14.9.2) — obsolete '85, REMOVED by 2002 (one Check for a compound ALTER).</summary>
    private void CheckAlterStatement(CobolParserCore.AlterStatementContext ctx) =>
        Check(Constructs.AlterRemoved2002, "the ALTER statement");

    /// <summary>ENTER (§1985:VI.6.12.2) — obsolete '85, REMOVED by 2002 (VCR Table 7 row 7.16), gated on recognition like ALTER.
    /// The statement is provided at no edition: <c>StatementBinder.BindEnter</c> reads
    /// this gate's verdict and refuses the statement with COBOL7240 where the verdict is no error (at 85, and under <c>--permissive</c>).</summary>
    private void CheckEnterStatement(CobolParserCore.EnterStatementContext ctx) =>
        Check(Constructs.EnterRemoved2002, "the ENTER statement");

    /// <summary>DELETE FILE (ISO 2023 §2023:14.9.10 Format 2) — a COBOL-2023 introduction. Recognition-based so a
    /// below-2023 DELETE FILE names its edition even when the file is undeclared (the binder returns a
    /// BoundUnsupported before a BoundKeyedDeleteFile — the bound-arm dropped it).</summary>
    private void CheckDeleteFileStatement(CobolParserCore.DeleteFileStatementContext ctx) =>
        Check(Constructs.DeleteFile2023, "the DELETE FILE statement");

    /// <summary>SET ADDRESS OF (ISO §2023:14.9.39 Format 7) — a COBOL-2002 introduction, gated on RECOGNITION of its
    /// spelling. The ONE <c>setToStatement</c> rule carries every <c>SET … TO</c> shape, and a
    /// statement that spells the ADDRESS phrase — an <c>ADDRESS OF data-name-1</c> receiver anywhere in the receiving
    /// LIST, or a §2023:8.4.3.11 data-address-identifier sender — is Format 7 by that spelling
    /// (<see cref="SetToStatementCst.SpellsAddressPhrase"/>, the same question SetBinder routes on), so there is one Check
    /// per statement however the operands are spelled. The plain
    /// <c>SET p TO q</c> / <c>SET p TO NULL</c> spelling is no recognition: only the resolved receivers make it
    /// Format 7.</summary>
    private void CheckSetToStatement(CobolParserCore.SetToStatementContext ctx)
    {
        if (ctx.SpellsAddressPhrase()) Check(Constructs.SetAddress2002, $"SET ADDRESS OF ({Edition.CiteRuleFrom2002("§2002:14.8.35 Format 7", "§2023:14.9.39 Format 7", y2014: "§2014:14.9.35 Format 7")})");
    }

    /// <summary>An ADDRESS-IDENTIFIER operand (ISO §2023:8.4.3.1.2 identifier Format 9 — the §2023:8.4.3.11 data arm or
    /// the §2023:8.4.3.13 program arm) — a COBOL-2002 introduction with the pointer classes. The
    /// <c>addressIdentifier</c> rule is the operand's GENERAL spelling; the SET Formats 7 and 9 name their
    /// senders' arms directly and carry their own statement gates, so this check fires exactly for the
    /// surfaces that take the identifier as an ordinary operand — today the CALL argument (§2023:14.9.4.3 SR3/SR4)
    /// — and for every future surface that spells it through the same rule.</summary>
    private void CheckAddressIdentifier(CobolParserCore.AddressIdentifierContext ctx)
    {
        if (ctx.functionAddressIdentifier() is null)   // that alternative's introduction is AddressIdentifierBinder.RefusedByEdition's
            Check(Constructs.AddressIdentifier2002, $"an address-identifier operand ({Edition.CiteRuleFrom2002("§2002:8.4.2.1.1 Format 9", "§2023:8.4.3.1.2 Format 9", y2014: "§2014:8.4.2.1.1 Format 9")})");
    }

    /// <summary>ALLOCATE (ISO §2023:14.9.3) — a COBOL-2002 introduction. Recognition-based so a below-2002 ALLOCATE
    /// names its edition even when its RETURNING fails to resolve (SR3/0869).</summary>
    private void CheckAllocateStatement(CobolParserCore.AllocateStatementContext ctx) =>
        Check(Constructs.Allocate2002, "the ALLOCATE statement");

    /// <summary>OPEN … SHARING (ISO §2023:14.9.27) — a COBOL-2002 introduction. Fires ONCE per OPEN even when several
    /// openClauses carry SHARING: the gate answers "does this statement use a post-85 construct", one edition
    /// diagnostic per statement, so the Any-over-the-groups is deliberate. It is NOT a claim that the phrase is
    /// statement-scoped — since each group's phrase binds to its own <c>BoundOpenFile</c>.</summary>
    private void CheckOpenStatement(CobolParserCore.OpenStatementContext ctx)
    {
        if (ctx.openClause().Any(c => c.sharingPhrase() is not null))
            Check(Constructs.FileSharingClause2002, "the OPEN SHARING phrase");
    }

    /// <summary>GOBACK … RETURNING/GIVING (ISO §2023:14.9.18) — a COBOL-2002 introduction. The RETURNING operand is
    /// the ONLY direct <c>dataReference</c> child of <c>gobackStatement</c> (the RAISING tail nests its own), so
    /// its presence ≡ the phrase. EXCLUDE a method context: inside a METHOD, GOBACK is a method-return
    /// (<c>BoundMethodReturn</c>, ungated) — CallBindGoback short-circuits to OoBindMethodGoback when InMethod. A UDF GOBACK is NOT
    /// excluded (it binds through CallBindGoback like a program). Recognition-based so an undeclared RETURNING
    /// operand (a BoundUnsupported before BoundGoback) still names its edition.</summary>
    private void CheckGobackStatement(CobolParserCore.GobackStatementContext ctx)
    {
        if (ctx.dataReference() is not null && !InMethodDefinition(ctx))
            Check(Constructs.GobackReturning2002, "GOBACK … RETURNING");
        // GOBACK itself is a 2002 introduction (§2023:14.9.18; §2023:14.9.16 in 2002). Fires only for a BARE GOBACK: when
        // RETURNING is present its more-specific 0900
        // (above) subsumes the 0880, and a METHOD GOBACK is a method return, never an activation return
        // (§2023:14.9.18.4 GR4).
        else if (ctx.dataReference() is null && !InMethodDefinition(ctx))
            Check(Constructs.GobackBare2002, "the GOBACK statement");
        // GOBACK … WITH NORMAL/ERROR STATUS (§2023:14.9.18.2) — a COBOL-2023 introduction (annex item 32: GOBACK
        // "now allows the same status phrase as the STOP statement"). DISTINCT edition from the STOP-status
        // gate (StopRunStatus2002 = 2002); the shared statusPhrase rule is 2002-gated on STOP, 2023 on GOBACK.
        // ⛔ NO InMethodDefinition EXCLUSION, unlike the two gates above, and the asymmetry is the rule's.
        // Those two exclude a method because §2023:14.9.18.4 GR4 makes a method's GOBACK a
        // different STATEMENT MEANING — a method return, not an activation return — so the phrase they gate
        // is not the phrase that was written. This gate asks a different question: was this SYNTAX available
        // in the targeted edition? §2023:14.9.18.2 is the ONE general format a method's GOBACK is written in, the
        // status phrase was added to it at 2023, and §2023:14.9.18.3 SR6/SR7/SR8 carry no context qualifier at
        // all.
        // ⛔ `.Length > 0`, NOT `is not null`: §2023:14.9.18.2's tail is a CHOICE-INDICATOR group, so
        // gobackStatement carries `(raisingPhrase | statusPhrase)*` and ANTLR's accessor returns an ARRAY —
        // which is never null, so a null test would fire this gate on EVERY GOBACK. STOP's own check is a null test
        // because `stopStatement` writes `(statusPhrase)?`.
        if (ctx.statusPhrase().Length > 0)
            Check(Constructs.GobackStatus2023, "the GOBACK … WITH NORMAL/ERROR STATUS phrase");
    }

    /// <summary>CALL phrases: ON OVERFLOW (the COBOL-74 synonym for ON EXCEPTION, REMOVED at 2023), RETURNING and the AS
    /// phrase. OVERFLOW fires on the ON OVERFLOW phrase (matching BoundCallProgram.UsedOverflowSpelling). An ARGUMENT's
    /// spelling (BY VALUE, OMITTED, a literal or expression) is judged in ONE place at every edition,
    /// CallBinder.Format1Narrowing, which reports the 2002 introduction below 2002 and the format from 2002 on:
    /// gating it here too would report it twice.</summary>
    private void CheckCallStatement(CobolParserCore.CallStatementContext ctx)
    {
        // The phrases are the ONE conditionalPhrases rule (kb/Work PB3830).
        if (ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.Overflow))
            Check(Constructs.CallOnOverflowRemoved2023, "the CALL statement");
        // CALL … RETURNING (§2023:14.9.4) — a 2002 introduction (Exec Step E — folded from the CallBinder gate).
        if (ctx.callReturningPhrase() is not null)
            Check(Constructs.CallReturning2002, "CALL … RETURNING");
        // CALL … AS {NESTED | program-prototype-name-1} (§2023:14.9.4.2 Format 2) — a 2002 introduction with the
        // program prototypes (§2023:8.9 reserves NESTED from 2002). The FMT-14.9.4.2 row carried this as residue
        // and re-measured it: an 85 compile accepted `CALL "X" AS NESTED` silently.
        if (ctx.callAsPhrase() is not null)
            Check(Constructs.CallAsPhrase2002, $"the CALL … AS phrase ({Edition.CiteRuleFrom2002("§2002:14.8.4.1 Format 3", "§2023:14.9.4.2 Format 2", y2014: "§2014:14.9.4.1 Format 3")})");
    }

    /// <summary>END-DISPLAY (§2023:14.9.11.2, a COBOL-2002 addition like every explicit scope terminator of the
    /// 2002 wave) — the registered end-accept twin had a gate and this had NONE, so `DISPLAY X END-DISPLAY`
    /// was silently accepted at 85.</summary>
    private void CheckDisplayStatement(CobolParserCore.DisplayStatementContext ctx)
    {
        for (int i = 0; i < ctx.ChildCount; i++)
            if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_DISPLAY })
            {
                Check(Constructs.EndDisplay2002, "the DISPLAY statement");
                break;
            }
        // §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be an unsigned integer." ISO/IEC 1989:2002 Annex F.2
        // item 46 lifts the sign half ("If the literal in a DISPLAY statement is numeric, it may be signed") and its
        // 14.8.10.2 prints no rule on the literal at all, so one row answers both halves: a signed literal, and one with
        // a digit position right of the decimal point (display-numeric-literal-2002).
        foreach (var literal in ctx.literal())
            if (literal.numericLiteral()?.signedNumericLiteral() is { } n && !Cobol85OperandForms.IsUnsignedIntegerLiteral(n))
            {
                using var _ = Sink.At(literal);
                Check(Constructs.DisplayNumericLiteral2002, $"the numeric literal {WrittenSource.Of(literal)}, which is not an unsigned integer, as a DISPLAY operand");
            }
    }

    /// <summary>END-ACCEPT (ISO §2023:14.9.1, a 2002 introduction): <c>acceptStatement</c> admits the terminator at every
    /// edition and this gate checks it; and the four-digit-year temporal phrases, also 2002's.</summary>
    private void CheckAcceptStatement(CobolParserCore.AcceptStatementContext ctx)
    {
        for (int i = 0; i < ctx.ChildCount; i++)
            if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_ACCEPT })
            {
                Check(Constructs.EndAccept2002, "the ACCEPT statement");
                break;
            }
        // The four-digit-year temporal phrases (§2023:14.9.1 — the 1985 formats list only bare DATE / DAY /
        // DAY-OF-WEEK / TIME): a 2002 introduction (Exec Step E — folded from the AcceptDisplayBinder gate).
        if (ctx.acceptSource() is { } src && (src.YYYYMMDD() ?? src.YYYYDDD()) is not null)
            Check(Constructs.AcceptFourDigitYear2002,
                src.DATE() is not null ? "ACCEPT FROM DATE YYYYMMDD" : "ACCEPT FROM DAY YYYYDDD");
    }

    /// <summary>INSPECT BACKWARD (ISO §2023:14.9.22.2; VCR row 77) — a COBOL-2023 introduction.</summary>
    private void CheckInspectStatement(CobolParserCore.InspectStatementContext ctx)
    {
        if (ctx.BACKWARD() is not null)
            Check(Constructs.InspectBackward2023, "INSPECT BACKWARD");
    }

    /// <summary>The INITIALIZE post-85 surface (ISO §2023:14.9.20) — WITH FILLER / TO VALUE / TO DEFAULT / the
    /// THEN connective, each a 2002 introduction with its own pinned code (REPLACING itself is COBOL-85).</summary>
    private void CheckInitializeStatement(CobolParserCore.InitializeStatementContext ctx)
    {
        if (ctx.FILLER() is not null)
            Check(Constructs.InitializeFiller2002, "INITIALIZE … WITH FILLER");
        if (ctx.initializeCategoryToValue() is not null)
            Check(Constructs.InitializeToValue2002, "INITIALIZE … TO VALUE");
        if (ctx.initializeDefaultPhrase() is not null)
            Check(Constructs.InitializeToDefault2002, "INITIALIZE … TO DEFAULT");
        if (ctx.initializeReplacingPhrase()?.THEN() is not null)
            Check(Constructs.InitializeThenReplacing2002, "INITIALIZE … THEN REPLACING");
    }

    /// <summary>⛔ THE CATEGORY-NAME WORDS THAT POST-DATE COBOL-85 (ISO §2023:14.9.20.2 "where category-name is:").
    /// Eight of the printed thirteen entered with the editions that made their DATA CATEGORY
    /// possible, and §2023:8.9 reserves each word from exactly that edition — BOOLEAN, DATA-POINTER, NATIONAL,
    /// NATIONAL-EDITED, OBJECT-REFERENCE and PROGRAM-POINTER from 2002, FUNCTION-POINTER from 2014,
    /// MESSAGE-TAG from 2023 (tests/version-matrix/reserved-words.json).
    /// The five COBOL-85 words are ungated.
    /// <para>The gate is HERE and not in the grammar on purpose: a category-name slot can hold nothing but a
    /// category-name, so no user-defined word competes for it and there is nothing for a
    /// <c>userWordHere</c> predicate to disambiguate — a named COBOL0900 that says which edition
    /// introduced the word beats the "no viable alternative" a grammar predicate would produce.</para></summary>
    private void CheckInitializeCategoryName(CobolParserCore.InitializeCategoryNameContext ctx)
    {
        string? id =
            ctx.BOOLEAN() is not null || ctx.DATA_POINTER() is not null || ctx.NATIONAL() is not null
                || ctx.NATIONAL_EDITED() is not null || ctx.OBJECT_REFERENCE() is not null
                || ctx.PROGRAM_POINTER() is not null ? Constructs.InitializeCategory2002
            : ctx.FUNCTION_POINTER() is not null ? Constructs.InitializeCategory2014
            : ctx.MESSAGE_TAG() is not null ? Constructs.InitializeCategory2023
            : null;                                   // the COBOL-85 five: ALPHABETIC/ALPHANUMERIC[-EDITED]/NUMERIC[-EDITED]
        if (id is not null) Check(id, $"INITIALIZE category-name {ctx.GetText()}");
    }

    /// <summary>⛔ ONE CATEGORY PER REPLACING ITEM AT COBOL-85. §1985:VI.6.17.2 prints the five
    /// category words of a REPLACING item in plain braces with no choice indicators, and §1985:IV.2.1.4: "When
    /// braces, { } , enclose a portion of a general format, one of the options contained within the braces must be
    /// either explicitly specified or implicitly selected." The choice indicators that make a category-name a SET
    /// (ISO §2023:14.9.20.2, §2023:5.2.6.4) are in the ISO/IEC 1989:2002 format (14.8.19.1), so a REPLACING item
    /// naming two or more categories is the 2002 form: the second word is where the 1985 item ends. Asked of the
    /// REPLACING item only — the VALUE phrase's category-name is a 2002 phrase whole (initialize-to-value-2002).</summary>
    private void CheckInitializeReplacingItem(CobolParserCore.InitializeReplacingItemContext ctx)
    {
        if (ctx.initializeCategory()?.initializeCategoryName() is { Length: > 1 } names)
        {
            using var _ = Sink.At(names[1]);
            Check(Constructs.InitializeReplacingCategorySet2002,
                $"INITIALIZE REPLACING {WrittenSource.Of(ctx.initializeCategory())} DATA, more than one category in one item");
        }
    }

    /// <summary>The optional word RECORD after REWRITE's record-name or FILE file-name (§2023:14.9.35.2): §1985:VII.4.5.2
    /// and §1985:IX.4.6.2 print REWRITE record-name-1 [FROM identifier-1] with no such word, and the 2002 format adds
    /// it.</summary>
    private void CheckRewriteStatement(CobolParserCore.RewriteStatementContext ctx)
    {
        CheckFilePhrase(ctx.FILE(), "REWRITE");
        if (ctx.RECORD() is { } record)
        {
            using var _ = Sink.At(record.Symbol);
            Check(Constructs.RewriteRecordWord2002, "the word RECORD after the record-name of a REWRITE statement");
        }
    }

    /// <summary>The <c>FILE file-name-1</c> alternative of a WRITE or REWRITE (§2023:14.9.51.2, §2023:14.9.35.2): the
    /// 1985 formats print <c>record-name-1</c> alone (§1985:VII.4.7.2, §1985:VII.4.5.2), and the 2002 formats add FILE
    /// (§2002:14.8.47.1, §2002:14.8.33.1). One gate for both statements.</summary>
    private void CheckWriteStatement(CobolParserCore.WriteStatementContext ctx)
    {
        CheckFilePhrase(ctx.FILE(), "WRITE");
        CheckRetryLockPlace(ctx);
    }

    /// <summary>WHERE A WRITE'S <c>[ retry-phrase ] [ WITH LOCK | WITH NO LOCK ]</c> PAIR STANDS — asked
    /// here, from the written order alone, for every WRITE. The 2002 Format 1 prints the pair AFTER the END-OF-PAGE
    /// phrases (§2002:14.8.47.1, rendered PDF page 580); the 2014 and 2023 Format 1 print it BEFORE them
    /// (§2014:14.9.47.1, §2023:14.9.51.2); and Format 2 prints it before INVALID KEY at every edition. The grammar
    /// parses the pair in either place as ONE element (<c>writeStatement</c>'s two alternatives), so this method
    /// is the one reader of which place was written:
    /// <list type="bullet">
    /// <item>after an END-OF-PAGE phrase: the 2002 place, <c>write-lock-phrases-after-end-of-page-2002</c> (COBOL0902
    /// from 2014, an error strict and a warning under --permissive with the meaning kept);</item>
    /// <item>before an END-OF-PAGE phrase: the 2014 place, <c>write-lock-phrases-before-end-of-page-2014</c> (COBOL0900
    /// below 2014);</item>
    /// <item>after conditional phrases none of which is an END-OF-PAGE phrase (INVALID KEY): no edition prints the
    /// pair there, so §2023:5.2.1's sequence rule refuses it at every edition (COBOL2987).</item>
    /// </list>
    /// A WRITE with no conditional phrase writes the pair in a place every edition prints, and the 1985 edition,
    /// which prints neither phrase, refuses the pair itself (<see cref="CheckRetryPhrase"/>,
    /// <see cref="CheckRecordLockPhrase"/>); the place rows still name their own edges there.</summary>
    private void CheckRetryLockPlace(CobolParserCore.WriteStatementContext ctx)
    {
        if (ctx.retryLockPhrases() is not { } pair || ctx.conditionalPhrases() is not { } phrases
            || phrases.conditionalPhrase().Length == 0)
            return;
        bool afterPhrases = pair.Start.TokenIndex > phrases.Start.TokenIndex;
        bool endOfPage = ConditionalPhrases.HasFamily(phrases, ConditionalPhraseFamily.EndOfPage);
        using var _ = Sink.At(pair);
        string written = $"the phrase '{WrittenSource.Of(pair)}'";
        if (afterPhrases && endOfPage)
            Check(Constructs.WriteLockPhrasesAfterEndOfPage2002, written);
        else if (endOfPage)
            Check(Constructs.WriteLockPhrasesBeforeEndOfPage2014, written);
        else if (afterPhrases)
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.FormatElementOutOfOrder.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.FormatElementOutOfOrder.Id,
                $"WRITE: '{WrittenSource.Of(pair)}' is written after the INVALID KEY phrases, but every edition's Format 2 "
                + "prints the retry phrase and the WITH LOCK phrase before them (" + Edition.CiteFrom2002("§2002:14.8.47.1", "§2023:14.9.51.2", y2014: "§2014:14.9.47.1") + "), and no "
                + "rule of that format frees the order, so the elements shall be written in the sequence the format "
                + $"gives ({Edition.FormatSequenceRule})", "WRITE", DiagnosticCatalog.FormatElementOutOfOrder.IsoSection));
    }

    private void CheckFilePhrase(Antlr4.Runtime.Tree.ITerminalNode? file, string verb)
    {
        if (file is null) return;
        using var _ = Sink.At(file.Symbol);
        Check(Constructs.WriteRewriteFilePhrase2002, $"{verb} FILE file-name-1");
    }

    /// <summary>The <c>FROM { identifier-1 | literal-1 }</c> phrase of WRITE, REWRITE and RELEASE (ISO §2023:14.9.51.2,
    /// §2023:14.9.35.2, §2023:14.9.32.2) — X3.23-1985 allows only an identifier as the FROM operand of all three; the
    /// literal form (a figurative constant included) is 2002+. ONE grammar rule carries the phrase for every
    /// statement that takes it, so this one gate covers each of them by construction (a gate on
    /// RELEASE alone would let WRITE / REWRITE … FROM literal-1 compile clean at --std 85). The statement is
    /// named from the phrase's parent, whose first token is its verb.</summary>
    private void CheckRecordFromPhrase(CobolParserCore.RecordFromPhraseContext ctx)
    {
        if (ctx.sendingOperand()?.literal() is not null)
            Check(Constructs.FromLiteral2002,
                $"{((Antlr4.Runtime.ParserRuleContext)ctx.Parent).Start.Text.ToUpperInvariant()} … FROM literal-1");
    }

    /// <summary>The Format-2 in-place table SORT (ISO §2023:14.9.40) — a 2002 introduction. The F2 shape is
    /// syntactic: a SORT with neither USING/GIVING nor INPUT/OUTPUT procedures (F1 requires an input AND an
    /// output leg, §2023:14.9.40.2), so recognition never needs the operand's resolved name class.</summary>
    private void CheckSortStatement(CobolParserCore.SortStatementContext ctx)
    {
        if (ctx.sortUsingPhrase() is null && ctx.sortInputProcedurePhrase() is null
            && ctx.sortGivingPhrase() is null && ctx.sortOutputProcedurePhrase() is null)
            Check(Constructs.TableSort2002, $"SORT of a table (Format 2, {Edition.CiteRuleFrom2002("§2002:14.8.36", "§2023:14.9.40", y2014: "§2014:14.9.36")})");
    }

    /// <summary>SORT/MERGE COLLATING SEQUENCE's national surface (ISO §2023:14.9.40.2 / §2023:14.9.24.2 —
    /// §2023:14.9.40.3 SR2 national collating): alphabet-name-2 of the IS form and the FOR ALPHANUMERIC/FOR
    /// NATIONAL forms are 2002 introductions (the national class); one gate per phrase on recognition.</summary>
    private void CheckSortCollatingPhrase(CobolParserCore.SortCollatingPhraseContext ctx)
    {
        if (ctx.cobolWord().Length > 1 || ctx.collatingForPhrase().Length > 0)
            Check(Constructs.SortCollatingNational2002, "COLLATING SEQUENCE alphabet-name-2 / FOR forms");
    }

    /// <summary>RAISE (ISO §2023:14.9.29) — the 2002+ exception-condition statement.</summary>
    private void CheckRaiseStatement(CobolParserCore.RaiseStatementContext ctx) =>
        Check(Constructs.RaiseStatement2002, "the RAISE statement");

    /// <summary>RESUME (ISO §2023:14.9.33) — the 2002+ exception-recovery statement.</summary>
    private void CheckResumeStatement(CobolParserCore.ResumeStatementContext ctx) =>
        Check(Constructs.ResumeStatement2002, "the RESUME statement");

    /// <summary>SET LAST EXCEPTION TO OFF (ISO §2023:14.9.39 Format 13) — the 2002+ saved-exception form.</summary>
    private void CheckSetLastExceptionStatement(CobolParserCore.SetLastExceptionStatementContext ctx) =>
        Check(Constructs.SetLastException2002, "SET LAST EXCEPTION TO OFF");

    /// <summary>SET CONTENT OF … TO … (ISO §2023:14.9.39.2 Format 15, numeric-content) — a COBOL-2014 introduction.
    /// A RECOGNITION gate, not a semantic one: the statement is self-identifying from its own grammar rule, so a
    /// below-edition occurrence names its edition even when the statement would also fail SR31/SR32.</summary>
    private void CheckSetContentStatement(CobolParserCore.SetContentStatementContext ctx) =>
        Check(Constructs.SetNumericContent2014, "the SET CONTENT OF … TO … statement (numeric-content, Format 15)");

    /// <summary>The statement-level RAISING phrase (ISO §2023:14.9.18.2 / §2023:14.9.14.2 F2 — the ONE rule GOBACK and
    /// the EXIT forms share) — 2002+ exception propagation. Distinct from the PROCEDURE DIVISION header
    /// RAISING clause (<c>raisingClause</c> → procedure-raising-2002).</summary>
    private void CheckRaisingPhrase(CobolParserCore.RaisingPhraseContext ctx) =>
        Check(Constructs.StatementRaising2002, "the GOBACK / EXIT … RAISING phrase");

    /// <summary>The AS externalized-name phrase (ISO §2023:8.3.2.2 2)) wherever an identification-division
    /// paragraph prints it — PROGRAM-ID §2023:11.10.2, FUNCTION-ID §2023:11.5.2, CLASS-ID §2023:11.3.2, INTERFACE-ID
    /// §2023:11.6.2, METHOD-ID §2023:11.7.2 — and on §2023:12.3.8.2's program-specifier, which shares the grammar rule.
    /// A 2002 introduction: X3.23-1985's PROGRAM-ID paragraph has no AS phrase and AS is user-definable
    /// there (the user-word-as-2002 twin). ONE arm for one rule, so a sixth AS site is gated by writing
    /// `externalizedNamePhrase?` and nothing else. The specifier's OWN
    /// repository-program-2002 gate stands beside this one exactly as options-paragraph-2002 stands beside
    /// arithmetic-standard-2002 — two true statements about one line of source.</summary>
    private void CheckExternalizedNamePhrase(CobolParserCore.ExternalizedNamePhraseContext ctx)
    {
        Check(Constructs.ExternalizedNameAs2002, "the AS externalized-name phrase");
    }

    /// <summary>The FUNCTION-ID paragraph of a function DEFINITION (§2023:11.5 Format 1) — with its END FUNCTION marker
    /// (§2023:10.7.2), a COBOL-2002 introduction (row FMT-10.7.2). The prototype format is gated once,
    /// on its <c>prototypePhrase</c>, by <see cref="CheckPrototypePhrase"/>; END FUNCTION closing a PROGRAM-ID
    /// unit is §2023:10.6.1's keyword rule at every edition (<c>SourceUnitShape</c>), so recognizing the paragraph
    /// covers every END FUNCTION an 85 source can write.</summary>
    private void CheckFunctionIdParagraph(CobolParserCore.FunctionIdParagraphContext ctx)
    {
        if (ctx.prototypePhrase() is null)
            Check(Constructs.FunctionDefinition2002, "a FUNCTION-ID paragraph (user-defined function definition)");
    }

    /// <summary>The IS PROTOTYPE tail — FUNCTION-ID's prototype format and §2023:11.10.2 Format 2 (PROGRAM-ID), both
    /// COBOL-2002 introductions. ONE parse node, <c>prototypePhrase</c>, identifies both, so the gate is
    /// recognition-fired here. It is not a BOUND-arm check over <c>BoundUnit.IsPrototype</c>:
    /// a parse rule identifies the construct, and the placement rule puts a recognition gate on the parse arm.</summary>
    private void CheckPrototypePhrase(CobolParserCore.PrototypePhraseContext ctx)
    {
        if (ctx.Parent is CobolParserCore.FunctionIdParagraphContext)
            Check(Constructs.FunctionPrototype2002, "a FUNCTION-ID … IS PROTOTYPE (function prototype)");
        else
            Check(Constructs.ProgramPrototype2002, "a PROGRAM-ID … IS PROTOTYPE (program prototype)");
    }

    /// <summary>PROGRAM-ID … RECURSIVE (ISO §2023:11.10) — a 2002 introduction. Recognized by TOKEN TYPE within
    /// the attribute list (the END-ACCEPT scan idiom), never by word text — the AS phrase is a sibling
    /// of the attribute list, not a member of it, so it cannot collide.</summary>
    private void CheckProgramIdAttributes(CobolParserCore.ProgramIdAttributesContext ctx)
    {
        if (FindsToken(ctx, CobolLexer.RECURSIVE))
            Check(Constructs.ProgramIdRecursive2002, "PROGRAM-ID … RECURSIVE");
    }

    private static bool FindsToken(Antlr4.Runtime.Tree.IParseTree node, int tokenType)
    {
        if (node is Antlr4.Runtime.Tree.ITerminalNode t) return t.Symbol.Type == tokenType;
        for (int i = 0; i < node.ChildCount; i++)
            if (FindsToken(node.GetChild(i), tokenType)) return true;
        return false;
    }

    /// <summary>The OPTIONS paragraph (ISO §2023:11.9) — a 2002 introduction (§2002:11.8.1 prints
    /// `OPTIONS. [ arithmetic-clause ] [ entry-convention-clause ] .` and §2002:F.1 item 6 adds the reserved
    /// word OPTIONS). The binder still returns <c>OptionsModel.Default</c> below 2002 (silent routing — this
    /// arm owns the diagnostic). The 2014-only clauses have their own checks below.</summary>
    private void CheckOptionsParagraph(CobolParserCore.OptionsParagraphContext ctx) =>
        Check(Constructs.OptionsParagraph2002, "the OPTIONS paragraph");

    /// <summary>The ARITHMETIC clause's mode keywords (ISO §2023:11.9.5). STANDARD is the dual-window
    /// 2002 mode: introduced 2002, obsolete 2014, DROPPED by 2023 (Annex E.2 item 21 — use STANDARD-DECIMAL);
    /// the Removed verdict is error-strict / warning-permissive (a permissive 2023 compile continues under
    /// standard arithmetic). STANDARD-BINARY / STANDARD-DECIMAL are 2014 keywords of the 2002 clause, so their introduction
    /// edges are here (NATIVE needs none: the paragraph row IS its introduction).</summary>
    private void CheckArithmeticMethod(CobolParserCore.ArithmeticMethodContext ctx)
    {
        if (ctx.STANDARD() is not null)
            Check(Constructs.ArithmeticStandard2002, "ARITHMETIC IS STANDARD");
        if (ctx.STANDARD_DECIMAL() is not null)
            Check(Constructs.ArithmeticStandardDecimal2014, "ARITHMETIC IS STANDARD-DECIMAL");
        if (ctx.STANDARD_BINARY() is not null)
            Check(Constructs.ArithmeticStandardBinary2014, "ARITHMETIC IS STANDARD-BINARY");
    }

    // The 2014 OPTIONS clauses (ISO §2023:11.9.6-§2023:11.9.11): the paragraph is 2002's, and each 2014 clause has its own introduction
    // row. ENTRY-CONVENTION is not one of them: the clause is in ISO/IEC 1989:2002 (§2002:11.8.5, ENTRY-CONVENTION IS
    // entry-convention-name-1), and at 2002 COBOL is the entry-convention-name this implementation defines (§2002:11.8.5.3 GR2: its
    // meaning is implementor-defined; docs/CONFORMANCE.md 2002-DOC-B.1-44 shares DOC-A.1-64), the convention 2014 made the
    // format's COBOL alternative, so no edition edge falls inside the clause.

    /// <summary>DEFAULT ROUNDED (ISO §2023:11.9.6) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckDefaultRoundedClause(CobolParserCore.DefaultRoundedClauseContext ctx) =>
        Check(Constructs.OptionsDefaultRounded2014, "the DEFAULT ROUNDED clause");

    /// <summary>INTERMEDIATE ROUNDING (ISO §2023:11.9.11) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckIntermediateRoundingClause(CobolParserCore.IntermediateRoundingClauseContext ctx) =>
        Check(Constructs.OptionsIntermediateRounding2014, "the INTERMEDIATE ROUNDING clause");

    /// <summary>FLOAT-BINARY (ISO §2023:11.9.8) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckFloatBinaryClause(CobolParserCore.FloatBinaryClauseContext ctx) =>
        Check(Constructs.OptionsFloatBinary2014, "the FLOAT-BINARY clause");

    /// <summary>FLOAT-DECIMAL (ISO §2023:11.9.9) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckFloatDecimalClause(CobolParserCore.FloatDecimalClauseContext ctx) =>
        Check(Constructs.OptionsFloatDecimal2014, "the FLOAT-DECIMAL clause");

    /// <summary>OPTIONS INITIALIZE (ISO §2023:11.9.10) — a 2023 clause of the 2002 OPTIONS paragraph (Annex E §2023:E.3.3
    /// item 33: a NEW 2023 clause using already-reserved words, not a 2014 clause).</summary>
    private void CheckOptionsInitializeClause(CobolParserCore.OptionsInitializeClauseContext ctx) =>
        Check(Constructs.OptionsInitialize2023, "the OPTIONS INITIALIZE clause");

    /// <summary>CURRENCY SIGN … WITH PICTURE SYMBOL (ISO §2023:12.3.7) — the 1985 clause had only the
    /// single-character literal form; the PICTURE SYMBOL form is 2002+.</summary>
    private void CheckCurrencySignClause(CobolParserCore.CurrencySignClauseContext ctx)
    {
        if (ctx.PIC() is not null)
            Check(Constructs.CurrencyPictureSymbol2002, "CURRENCY SIGN … WITH PICTURE SYMBOL");
    }

    /// <summary>Whether <paramref name="ctx"/> is nested inside a METHOD definition (the parse-tree analogue of
    /// the binder's <c>InMethod</c> flag) — the GOBACK-RETURNING exclusion.</summary>
    private static bool InMethodDefinition(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.MethodDefinitionContext) return true;
        return false;
    }

    /// <summary>The logical XOR / EXCLUSIVE-OR operator (ISO §2023:8.8.4.9) — a COBOL-2023 introduction, recognized as
    /// the ONE <c>xorOperator</c> node every tier spells it through (the condition's leading and succeeding tiers
    /// and the EVALUATE partial-expression spine alike). The gate does not hang off <c>logicalXorExpression</c>
    /// alone: an XOR inside a partial expression (<c>WHEN &gt; 5 XOR &lt; 3</c>) would compile clean below 2023.
    /// The body is <see cref="LogicalOperatorGate"/>, shared with the directive stage.</summary>
    private void CheckXorOperator(CobolParserCore.XorOperatorContext ctx)
    {
        LogicalOperatorGate.Check(Edition, Sink, ctx);
    }

    /// <summary>The LOGICAL NOT of an abbreviated relation (<c>A &gt; B AND NOT &gt;= C</c>; §1985:VI.6.3.3 GRL2.2) — the
    /// grammar's one <c>negatedAbbreviatedRelation</c> node, which the superset grammar parses at every edition. Its two shapes have two
    /// edition histories, so the gate asks <see cref="NegatedAbbreviationForms.Of"/> which one it is.
    /// NOT before an IS-led simple relational operator (<c>NOT IS &gt; C</c>) stays legal in 2002, where
    /// §2002:8.8.4.2.4.3 GR2b makes it part of the operator, and leaves the format in 2014 (§2014:8.8.4.2.4.1). Every
    /// other shape is prohibited from 2002: NOT before 'greater than or equal to' and 'less than or equal to'
    /// (§2002:F.1 item 22) and NOT before IS NOT (§2002:8.8.4.2.4.2 SR3).</summary>
    private void CheckNegatedAbbreviatedRelation(CobolParserCore.NegatedAbbreviatedRelationContext ctx)
    {
        if (NegatedAbbreviationForms.Of(ctx) == NegatedAbbreviationForm.IsLedSimpleOperator)
            Check(Constructs.AbbreviatedNotIsSimpleOperatorRemoved2014, "NOT before an IS-led simple relational operator of an abbreviated relation");
        else
            Check(Constructs.AbbreviatedNotLogicalRemoved2002, "NOT before the relational operator of an abbreviated relation");
    }

    /// <summary>The target-less <c>GO TO.</c> (ISO §2023:14.9.17; the ANSI-85 alterable GO TO, REMOVED by 2002) —
    /// the grammar's third <c>goToStatement</c> alternative, asked of the ONE format classifier rather than
    /// re-derived from optional children. The condition is not spelled
    /// <c>procedureName().Length == 0 &amp;&amp; dataReference() is null</c> here AND, in its own words, at
    /// <c>BindGoTo</c> and <c>AlterBindBareGoTo</c> — three copies of one format rule would let a
    /// <c>GO TO DEPENDING</c> with no names slip between them. No shape can reach this visitor that
    /// is not one of the two printed formats or this gated legacy arm.</summary>
    private void CheckGoToStatement(CobolParserCore.GoToStatementContext ctx)
    {
        if (GoToFormats.Of(ctx) is GoToFormat.AnsiAlterable)
            Check(Constructs.BareGotoRemoved2002, "the GO TO statement");
    }

    /// <summary>ROUNDED MODE IS (ISO §2023:14.7.4) — a COBOL-2014 introduction (the explicit MODE phrase + the 8-mode
    /// set); a bare ROUNDED is version-invariant. One <c>roundedPhrase</c> per receiver → one node here,
    /// matching the per-receiver RoundingOf gate.</summary>
    private void CheckRoundedPhrase(CobolParserCore.RoundedPhraseContext ctx)
    {
        if (ctx.roundingModeName() is not null)
            Check(Constructs.RoundedModeIs2014, "the ROUNDED MODE IS phrase");
    }

    /// <summary>The RETRY phrase (ISO §2023:14.7.9) on OPEN/READ/WRITE/REWRITE/DELETE/DELETE-FILE — a COBOL-2002
    /// introduction. ONE grammar rule at six sites → one check; the phrase's very EXISTENCE is already
    /// governed by the grammar (the OPEN site's <c>{editionHasRetryPhrase() || retryPhraseAhead()}?</c> forward-detect only
    /// enters the phrase on an unambiguous numeric tail), so presence IS the gate, once per phrase.</summary>
    private void CheckRetryPhrase(CobolParserCore.RetryPhraseContext ctx)
    {
        Check(Constructs.RetryPhrase2002, "the RETRY phrase");
    }

    /// <summary>The verb lock-RETENTION phrase (WITH LOCK / WITH NO LOCK) on READ/WRITE/REWRITE
    /// (ISO §2023:14.9.30/.51/.35) — a COBOL-2002 introduction. The where-string names the verb from the parent
    /// statement type (matching CheckRecordLockPhrase's <c>verb</c> argument). DISTINCT from the READ …
    /// ADVANCING ON LOCK occurrence (same constructId, a different where-string —
    /// <see cref="CheckReadAdvancingOnLock"/>) and from
    /// IGNORING LOCK: §2023:14.9.30.2 prints all three as separate syntax elements, all three gate on
    /// recognition, and a READ writing more than one reports the introduction once per phrase.</summary>
    private void CheckRecordLockPhrase(CobolParserCore.RecordLockPhraseContext ctx)
    {
        string verb = (ctx.Parent is CobolParserCore.RetryLockPhrasesContext pair ? pair.Parent : ctx.Parent) switch
        {
            CobolParserCore.WriteStatementContext => "WRITE",
            CobolParserCore.RewriteStatementContext => "REWRITE",
            _ => "READ",   // readStatement — the sequential (StatementBinder) and keyed (KeyedIo) READ both route here
        };
        Check(Constructs.RecordLockPhrase2002, $"a record-lock phrase on {verb}");
    }

    /// <summary>READ … IGNORING LOCK (ISO §2023:14.9.30) — the SAME COBOL-2002 introduction as the retention
    /// phrase above, and it needs its own check only because §2023:14.9.30.2 prints the two in DIFFERENT brackets, which
    /// gives them different grammar rules. Same where-string as the READ case above, so a program writing both phrases
    /// reports the introduction once per phrase.</summary>
    private void CheckReadIgnoringLock(CobolParserCore.ReadIgnoringLockContext ctx)
    {
        Check(Constructs.RecordLockPhrase2002, "a record-lock phrase on READ");
    }

    /// <summary>The INVOKE statement (ISO §2023:14.9.23) — a COBOL-2002 introduction. <c>invokeStatement</c> is a
    /// dedicated grammar rule reached from exactly one place (<c>StatementBinder</c> → <c>OoBindInvoke</c>),
    /// so presence IS the gate — and recognition fixes both halves of the bound arm's <c>case BoundInvoke</c>:
    /// an INVOKE whose target resolves to neither a data item nor a class returns COBOL0823 before any
    /// node exists (it named no edition at --std 85), and <c>BoundInvoke</c> is equally the bound form of a
    /// PROPERTY get/set re-write and of NEW / SELF-NEW, which the where-string called "the INVOKE
    /// statement".</summary>
    private void CheckInvokeStatement(CobolParserCore.InvokeStatementContext ctx) =>
        Check(Constructs.Invoke2002, "the INVOKE statement");

    /// <summary>The communication facility (ISO/IEC 1989:2002 Annex A): accepted at COBOL-85, obsolete at 2002, deleted by 2014, each of its
    /// constructs gated on RECOGNITION because every rule is the union grammar, so a statement is named even where no communication section declares its cd-name.</summary>
    private void CheckCommunicationSection(CobolParserCore.CommunicationSectionContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the COMMUNICATION SECTION");

    private void CheckAcceptMessageCountStatement(CobolParserCore.AcceptMessageCountStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the ACCEPT MESSAGE COUNT statement");

    private void CheckEnableStatement(CobolParserCore.EnableStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the ENABLE statement");

    private void CheckDisableStatement(CobolParserCore.DisableStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the DISABLE statement");

    private void CheckPurgeStatement(CobolParserCore.PurgeStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the PURGE statement");

    private void CheckCommunicationReceiveStatement(CobolParserCore.CommunicationReceiveStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the RECEIVE statement (communication facility)");

    private void CheckCommunicationSendStatement(CobolParserCore.CommunicationSendStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the SEND statement (communication facility)");

    /// <summary>The COBOL-85 password of ENABLE and DISABLE, which ISO/IEC 1989:2002 A.2.2.1 and A.2.3.1 do not print.</summary>
    private void CheckCommunicationKeyPhrase(CobolParserCore.CommunicationKeyPhraseContext ctx) =>
        Check(Constructs.CommunicationKeyPhraseRemoved2002, "the KEY phrase");

    /// <summary>The asynchronous messaging statements, RECEIVE (ISO §2023:14.9.31) and SEND (§2023:14.9.38) — a COBOL-2023
    /// introduction (§2023:E.3.2 item 1), gated on RECOGNITION. Both arms are the union grammar:
    /// they parse at every edition, because §2023:8.9 reserves the two verbs at COBOL-85 for the '85 communication
    /// module and at 2023 for this facility with a user-word gap between, so a reservation predicate on them
    /// would recognize the 2023 formats at --std 85 and compile them under a warning naming the 2023 facility.
    /// At 2023 the binder binds it (MessagingBinder).</summary>
    private void CheckMessagingReceiveStatement(CobolParserCore.MessagingReceiveStatementContext ctx) =>
        Check(Constructs.AsyncMessaging2023, "the RECEIVE statement (asynchronous messaging)");

    /// <summary>SEND — the RECEIVE arm's twin; see <see cref="CheckMessagingReceiveStatement"/>.</summary>
    private void CheckMessagingSendStatement(CobolParserCore.MessagingSendStatementContext ctx) =>
        Check(Constructs.AsyncMessaging2023, "the SEND statement (asynchronous messaging)");

    /// <summary>The VALIDATE statement (ISO §2023:14.9.50) — a COBOL-2002 introduction, gated on RECOGNITION.
    /// The arm is the union grammar like RECEIVE and SEND, so <c>VALIDATE WS-A.</c> at --std 85 reaches here
    /// and names the edition instead of failing as a bare parse error at its operand. From 2002 the statement is
    /// accepted inert by the binder (COBOL1580, Annex A.4.14).</summary>
    private void CheckValidateFacilityStatement(CobolParserCore.ValidateFacilityStatementContext ctx) =>
        Check(Constructs.ValidateStatement2002, "the VALIDATE statement");

    /// <summary>A clause of the §2023:13.16.2 validation-clauses group — the VALIDATE facility's data description
    /// syntax, a COBOL-2002 introduction, gated on RECOGNITION. The arm is the union grammar, so at
    /// --std 85 <c>05 A PIC X(4) DEFAULT IS "AB".</c> reaches here and names the edition where the {is2002()}?
    /// construct gate made it a generic COBOL5506 or COBOL1941. From 2002 the clause is the VALIDATE facility's and binds
    /// (<c>ValidateBinder</c>). Ungated by entry kind: the clause exists only from 2002 wherever it is written. Nothing below it is
    /// diagnosed by the version pass (one diagnostic per clause): below 2002 the clause is refused whole, and from 2002 the binder screens it.
    /// A COBOL-85 name spelled DEFAULT, PRESENT, VALIDATE-STATUS or VAL-STATUS never reaches here: the
    /// reservation gate retypes a declared free word to a user-defined word.</summary>
    private Descent CheckValidationClause(CobolParserCore.ValidationClauseContext ctx)
    {
        Check(Constructs.ValidationClauses2002, $"the {ClauseName(ctx)} clause");
        return Descent.None;
    }

    /// <summary>Words that lead a clause but carry no identity: §2023:5.2.3 optional words, not underlined in the printed general formats,
    /// dropped when the clause is named from its leading keywords (<c>DEFAULT IS "AB"</c> is the DEFAULT clause).</summary>
    private static readonly HashSet<string> Connectives = new(CobolNames.Comparer) { "IS", "ARE" };

    /// <summary>The clause named from its OWN leading keywords: the terminals before the first sub-rule, minus the §2023:5.2.3 optional
    /// connectives. Yields CLASS · DEFAULT · DESTINATION · INVALID WHEN · PRESENT WHEN · VARYING · VALIDATE-STATUS · VAL-STATUS, with no
    /// code per alternative. The grammar contract it rests on: an alternative of <c>validationClause</c> puts its operands in a sub-rule,
    /// never inline as terminals (<c>validateClassOperand</c> exists for that reason), so the CLASS clause is never named after its operand.</summary>
    private static string ClauseName(CobolParserCore.ValidationClauseContext ctx)
    {
        var words = new List<string>();
        var alt = ctx.GetChild(0);   // the matched alternative's own context; its leading terminals are the keywords
        for (int i = 0; i < alt.ChildCount; i++)
        {
            if (alt.GetChild(i) is not Antlr4.Runtime.Tree.ITerminalNode t) break;
            string w = t.GetText().ToUpperInvariant();
            if (!Connectives.Contains(w)) words.Add(w);
        }
        return words.Count > 0 ? string.Join(' ', words) : alt.GetText().ToUpperInvariant();
    }

    /// <summary>The §2023:13.18.63 format-5 content-validation tail of a level-88 VALUE clause — the same COBOL-2002
    /// facility and the same recognition gate as <see cref="CheckValidationClause"/>.</summary>
    private Descent CheckValidateValidPhrase(CobolParserCore.ValidateValidPhraseContext ctx)
    {
        Check(Constructs.ValidationClauses2002,
            $"the VALUE clause's '{(ctx.VALID() is not null ? "VALID" : "INVALID")}' phrase");
        return Descent.None;
    }

    /// <summary>The INLINE METHOD INVOCATION (ISO §2023:8.4.3.4 — the §2023:8.4.3.1.2 Format 4 identifier), gated
    /// with the rest of the object-orientation facility at 2002.
    /// <para>⛔ IT IS GATED ON RECOGNITION. The identifier(args) form has NO distinctive token (ambiguous with
    /// subscripting and function-reference), so it could not yield a distinct COBOL0900 below 2023; the
    /// REAL construct is led by the §2023:8.7.4 invocation operator
    /// <c>::</c>, which is unambiguous with everything — so a below-2002 inline invocation names the
    /// edition instead of failing as punctuation.</para>
    /// <para>THE EDITION EDGE IS QUOTED from the edition texts: §2002:8.4.2.4 defines the
    /// construct ("Inline method invocation references a temporary data item returned from invocation of a
    /// method") on an operand "of class object" (§2002:8.4.2.4.2 SR2); COBOL-85's identifier is a function-identifier
    /// or a qualified, subscripted, reference-modified data-name (§1985:IV.4.3.8.5), over three classes of data,
    /// "alphabetic, numeric, and alphanumeric" (§1985:IV.4.3.3 p1); and §2002:F.2 item 82 states the change:
    /// "Support for object oriented programming has been added."</para></summary>
    private void CheckInlineMethodInvocation(CobolParserCore.InlineMethodInvocationContext ctx)
    {
        Check(Constructs.InlineMethodInvocation2002, "an inline method invocation (the '::' operator)");
    }

    /// <summary>The object-view (ISO §2023:8.4.3.5, identifier Format 5 — <c>identifier-1 AS …</c>), gated
    /// on RECOGNITION like its Format-4 sibling above, and on the same quoted edge: §2002:8.4.2.5
    /// defines it on an operand "of class object" (§2002:8.4.2.5.2 SR1), COBOL-85's identifier and its three classes of
    /// data have no such form (§1985:IV.4.3.8.5, §1985:IV.4.3.3 p1), and §2002:F.2 item 82 states the change. The receiving superset parse (§2023:8.4.3.5.3 SR2, a <c>nonReceivableIdentifier</c> carrying
    /// the AS phrase) is the same construct written where it is refused, so it is gated alike and a COBOL-85 program
    /// is told the edition.</summary>
    private void CheckObjectView(CobolParserCore.ObjectViewContext ctx)
    {
        Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
    }

    /// <inheritdoc cref="CheckObjectView"/>
    private void CheckNonReceivableIdentifier(CobolParserCore.NonReceivableIdentifierContext ctx)
    {
        if (ctx.objectViewPhrase().Length != 0)
            Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
    }

    /// <summary>START … FIRST / … LAST (ISO §2023:14.9.41.2 general format — <c>cite.py --check 14.9.41.2 "FIRST"</c>
    /// OK, the printed alternative stack <c>FIRST | LAST | KEY …</c>) — a COBOL-2002 introduction. FIRST and
    /// LAST are ONE construct gated once, and §2023:14.9.41.3 SR2 ("If the organization of the file referenced by
    /// file-name-1 is sequential, either the FIRST or the LAST phrase shall be specified" —
    /// <c>cite.py --check 14.9.41.3</c> OK) makes the phrase MANDATORY on a sequential file rather than
    /// different there, so the gate cannot depend on the organization and must not be reachable only through
    /// the arm that resolves one.</summary>
    private void CheckStartStatement(CobolParserCore.StartStatementContext ctx)
    {
        if (ctx.FIRST() is not null || ctx.LAST() is not null)
            Check(Constructs.StartFirstLast2002, $"START {(ctx.LAST() is not null ? "LAST" : "FIRST")}");
    }

    /// <summary>START … KEY … WITH LENGTH (ISO §2023:14.9.41.2 — the printed <c>[ WITH LENGTH
    /// arithmetic-expression-1 ]</c> bracket; <c>cite.py --check 14.9.41.2 "arithmetic-expression-1"</c> OK
    /// lands on that very line — quote the operand, not <c>"WITH LENGTH"</c>, which the underline markup
    /// splits) — a COBOL-2002 introduction, one Check per phrase. Its own check rather than a branch of the START one because
    /// <c>startWithLength</c> is its own grammar rule
    /// with exactly one use site (<c>startKeyPhrase</c>), so presence IS the gate. §2023:14.9.41.3 SR8 ("If the
    /// LENGTH phrase is specified, file-name-1 shall reference a file with indexed organization" —
    /// <c>cite.py --check 14.9.41.3 "If the LENGTH phrase is specified, file-name-1 shall reference a file
    /// with indexed organization"</c> OK) restricts the phrase to indexed organization; that is a SYNTAX RULE
    /// the binder reports separately and NOT this gate's business — an ill-organized START must still name the
    /// edition of the phrase it wrote.</summary>
    private void CheckStartWithLength(CobolParserCore.StartWithLengthContext ctx)
    {
        Check(Constructs.StartWithLength2002, "the START … WITH LENGTH phrase");
    }

    /// <summary>START … KEY with a REVERSE-SEARCH relational operator — LESS, NOT GREATER or LESS OR EQUAL,
    /// symbols included — a COBOL-2002 introduction (start-reverse-operators-2002). ISO
    /// §2023:14.9.41.4 splits the operator set by search direction: GR9 b) (<c>cite.py --check 14.9.41.4 "If the
    /// relational operator is LESS, NOT GREATER, or LESS OR EQUAL, the file position indicator is set to the
    /// relative record number of the first logical record in the file whose key satisfies the comparison
    /// searching the file in reverse order"</c> OK) for a relative file and GR17 d) (<c>cite.py --check
    /// 14.9.41.4 "If the relational operator is LESS, NOT GREATER, or LESS OR EQUAL, the file is searched in
    /// reverse order"</c> OK) for an indexed one, and §2023:A.3 item 39 (<c>cite.py --check A.3 "the relational
    /// operators LESS, NOT GREATER, or LESS OR EQUAL in the START statement are dependent on the capabilities of
    /// the processor"</c> OK) binds that set to READ … PREVIOUS as ONE reverse-access capability — the
    /// capability <see cref="CheckReadDirection"/> gates at 2002. The operator is folded by
    /// <see cref="RelationalOperators.Of"/>, the fold the binder gives the same START
    /// (<c>KeyedIoBinder</c>), so "reverse" is decided once: <see cref="RelationalOperator.Less"/> and
    /// <see cref="RelationalOperator.LessOrEqual"/> are exactly GR9 b)'s LESS / NOT GREATER / LESS OR EQUAL, and
    /// NOT LESS (<see cref="RelationalOperator.GreaterOrEqual"/>) stays in the COBOL-85 forward set. On
    /// the parse arm, like its two START siblings, because the operator is a PARSE fact: an ill-organized or
    /// unbindable START still names the edition of what it wrote.</summary>
    private void CheckStartKeyPhrase(CobolParserCore.StartKeyPhraseContext ctx)
    {
        var op = ctx.comparisonOperator();
        if (RelationalOperators.Of(op) is RelationalOperator.Less or RelationalOperator.LessOrEqual)
            Check(Constructs.StartReverseOperators2002,
                "START … KEY " + string.Join(" ", op.children.Select(t => t.GetText())));
    }

    /// <summary>READ … PREVIOUS (ISO §2023:14.9.30.2 Format 1 braces) — a COBOL-2002 introduction. The gate is on
    /// the PREVIOUS alternative of <c>readDirection</c> only: NEXT is the non-underlined default alternative
    /// (§2023:14.9.30.3 SR8 — <c>cite.py --check 14.9.30.3 "the PREVIOUS phrase"</c> OK: "If neither the NEXT
    /// phrase nor the PREVIOUS phrase is specified and ACCESS MODE SEQUENTIAL is specified … the NEXT phrase
    /// is implied"), so an implied direction is not a written phrase and does not gate. ONE check serves the sequential and
    /// the keyed READ alike: <c>readDirection</c> has a single use site.</summary>
    private void CheckReadDirection(CobolParserCore.ReadDirectionContext ctx)
    {
        if (ctx.PREVIOUS() is not null)
            Check(Constructs.ReadPrevious2002, "READ … PREVIOUS");
    }

    /// <summary>READ … ADVANCING ON LOCK (ISO §2023:14.9.30.2 bracket 1) — the SAME COBOL-2002 record-lock
    /// introduction as <see cref="CheckRecordLockPhrase"/> and <see cref="CheckReadIgnoringLock"/>, the third printed lock
    /// spelling. §2023:14.9.30.3 SR6 ("None of the phrases ADVANCING,
    /// AT END, NEXT, NOT AT END, or PREVIOUS shall be specified if ACCESS MODE RANDOM is specified in the file
    /// control entry for file-name-1" — <c>cite.py --check 14.9.30.3 "ADVANCING"</c> OK) restricts WHERE the
    /// phrase may be written; <c>Validation.CheckReadRandomAccessPhrases</c> reports that from the binder, and
    /// the EDITION of the phrase is not conditional on the access mode the binder resolves.
    /// The where-string is not the retention phrase's: the two are distinct occurrences, and a READ writing both reports the
    /// introduction once per phrase.</summary>
    private void CheckReadAdvancingOnLock(CobolParserCore.ReadAdvancingOnLockContext ctx)
    {
        Check(Constructs.RecordLockPhrase2002, "the READ … ADVANCING ON LOCK phrase");
    }

    /// <summary>Site — the ONE activation-argument operand brace, <c>expressionArgument</c>: CALL's
    /// keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.4.2 Format 2), the INVOKE
    /// statement's keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.23.2), and the inline method
    /// invocation's (§2023:8.4.3.4.2, whose §2023:8.4.3.4.4 GR1 makes them INVOKE's arguments). The BooleanOperators2002 half is
    /// unreachable for the INVOKE forms (the constructs are themselves 2002) but live for CALL; the SHIFT half is live
    /// everywhere: <c>BY CONTENT B1 B-SHIFT-L 2</c> is a 2023 operator inside a 2002 statement.</summary>
    private void CheckExpressionArgument(CobolParserCore.ExpressionArgumentContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>The omitted-argument facility's callee surfaces — COBOL-2002 introductions on
    /// one construct row: the OPTIONAL formal-parameter phrase (§2023:14.2.2) and the §2023:8.8.4.8 omitted-argument condition.
    /// The CALL's OMITTED argument is CallBinder.Format1Narrowing's.</summary>
    private void CheckUsingParameter(CobolParserCore.UsingParameterContext ctx)
    {
        if (ctx.OPTIONAL() is not null)
            Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
    }

    /// <summary>PROCEDURE DIVISION USING … [BY] REFERENCE (ISO §2023:14.2.1 using-phrase) — a COBOL-2002 introduction,
    /// the twin of <see cref="CheckUsingByValue"/>: the 1985 header is <c>PROCEDURE DIVISION [USING {data-name-1} ...]</c>
    /// with no BY phrase (§1985:X.5.1). Fires on recognition of REFERENCE, once per phrase; the
    /// node exists only when REFERENCE is written, so a plain <c>USING L1</c> never reaches it.</summary>
    private void CheckUsingByReference(CobolParserCore.UsingByReferenceContext ctx)
    {
        Check(Constructs.PdHeaderByReference2002, "the PROCEDURE DIVISION USING BY REFERENCE phrase");
        if (ctx.OPTIONAL() is not null)
            Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
    }

    private void CheckComparisonExpression(CobolParserCore.ComparisonExpressionContext ctx)
    {
        if (ctx.OMITTED() is not null)
            Check(Constructs.OmittedArguments2002, "the omitted-argument condition");
    }

    /// <summary>Site 1 — a boolean expression in a CONDITION (§2023:8.8.4.2.2 relation / §2023:8.8.4.3 simple
    /// condition). A B-op-free comparison uses the untouched shared comparison rule and never enters here.</summary>
    private void CheckPrimaryCondition(CobolParserCore.PrimaryConditionContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>Site — an EVALUATE selection SUBJECT that is boolean-expression-1 (§2023:14.9.13.2).
    /// The same introduction gates as every other host: the operators (2002) and the shifts (2023).</summary>
    private void CheckEvaluateSubject(CobolParserCore.EvaluateSubjectContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>Site — an EVALUATE selection OBJECT that is boolean-expression-2 (§2023:14.9.13.2). The
    /// partial-expression object's gate is the binder's (<c>EvaluateBinder</c>'s partial-expression arm), because
    /// three parses make that one form and only the bound symbol tells a bare class-name from identifier-2
    ///.</summary>
    private void CheckEvaluateWhenItem(CobolParserCore.EvaluateWhenItemContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>Site 2 — the COMPUTE Format 2 RHS (ISO §2023:14.9.8). The F1 arithmetic alternative has no
    /// <c>booleanExpression</c>.</summary>
    private void CheckComputeStatement(CobolParserCore.ComputeStatementContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>§2023:14.9.23.2's OMITTED operand of the INVOKE statement, on the same construct row as
    /// CALL's twin. The argument's boolean operators are gated at <see cref="CheckExpressionArgument"/>.</summary>
    private void CheckInvokeArgument(CobolParserCore.InvokeArgumentContext ctx)
    {
        if (ctx.OMITTED() is not null)
            Check(Constructs.OmittedArguments2002, "the OMITTED argument");
    }

    /// <summary>An intrinsic-function ARGUMENT that is a boolean expression (§2023:8.4.3.2.3 SR8 —
    /// `INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B)`): the same boolean-operator introduction gates as every other
    /// boolean-expression site (the 2002 data / the 2023 shift operators).</summary>
    private void CheckFunctionArgument(CobolParserCore.FunctionArgumentContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>A concatenation expression — the <c>&amp;</c> operator joining literals (ISO §2023:8.8.3) — is a
    /// COBOL-2002 introduction (concat-operator-2002; roadmap D6). POSITION-BLIND:
    /// §2023:8.8.3.3 GR3 lets a concat stand anywhere a literal may (VALUE clauses,
    /// SPECIAL-NAMES operands, statement operands, FUNCTION arguments), and no data-side gate covers the
    /// construct — recognition of the parse node IS the one funnel. One Check per concatenation
    /// expression; the &amp; token appears in no other rule, so recognition is exact. The §2023:8.8.3.2 SR
    /// checks are the binder's ConcatFolder, not gates: same class and no ALL figurative are edition-invariant,
    /// and the length cap is the edition's (<c>ConcatFolder.ResultLengthViolation</c>: 160 character positions below
    /// COBOL-2014, 8,191 from it).</summary>
    private void CheckConcatenationExpression(CobolParserCore.ConcatenationExpressionContext ctx)
    {
        Check(Constructs.ConcatOperator2002, "a concatenation expression (the & operator)");
    }

    /// <summary>A STRING statement whose DELIMITED phrase is OMITTED — ISO §2023:14.9.43.3 SR9, "The DELIMITED phrase may
    /// be omitted only immediately preceding the INTO phrase. If it is omitted, DELIMITED BY SIZE is implied" — is a
    /// post-1985 form (string-delimited-omitted-2002; VCR row 7.31): COBOL-85's STRING closes every
    /// sending group with its DELIMITED phrase. The omission is visible in exactly one place, the LAST sending phrase
    /// (an earlier phrase with no DELIMITED of its own belongs to the next one's, SR9's own reading), and is
    /// reported there.</summary>
    private void CheckStringStatement(CobolParserCore.StringStatementContext ctx)
    {
        if (ctx.stringSendingPhrase() is [.., { } last] && last.delimitedByPhrase() is null)
        {
            using var _ = Sink.At(last);
            Check(Constructs.StringDelimitedOmitted2002, "a STRING statement with no DELIMITED phrase before INTO");
        }
    }

    /// <summary>The relational operator <c>&lt;&gt;</c> — "an abbreviation for NOT EQUAL" (ISO §2023:8.7.5.2 SR11), a special
    /// character word of §2023:8.3.2.4.2 SR2) — is a COBOL-2014 introduction (not-equal-operator-2014):
    /// the COBOL-85 operators are the GREATER / LESS / EQUAL forms, their symbols and NOT, the 2002 text's
    /// clause 8.7.5.2 ends its abbreviation rules at <c>&lt;=</c> (§2002:8.7.5.2 SR8), and §2014:E.3 item 23 adds
    /// "The symbol &lt;&gt; … as an extended relational operator". The one arm that answers for
    /// every relation condition, because <c>comparisonOperator</c> is the only rule that spells the NOTEQUAL token.
    /// One Check per operator written; the word forms (<c>NOT EQUAL TO</c>, <c>NOT =</c>) are COBOL-85 and never reach it.
    /// The body is <see cref="RelationalOperatorGate"/>, shared with the directive stage: a <c>&gt;&gt;IF</c> relation is
    /// a fragment this walk never reaches.</summary>
    private void CheckComparisonOperator(CobolParserCore.ComparisonOperatorContext ctx)
    {
        RelationalOperatorGate.Check(Edition, Sink, ctx);
    }

    // Which cobolWord token TYPES are checked POSITION-BLIND: IDENTIFIER occurrences are ALWAYS genuine words (the lexer
    // didn't tokenize them), and they carry the whole newly-reserved payload (the Annex-E 2023 additions lex as IDENTIFIER).
    // The six EC-band tokens are ALSO checked everywhere: §2023:8.9-reserved since 2002 (except the context-sensitive
    // STATEMENT, inert in the table), and their keyword uses parse through dedicated statement rules, never a name slot. The
    // REMAINING allowlisted tokens (the screen/report/OPTIONS bands: COL, COLUMN, AUTO, …) are checked POSITION-AWARE: the
    // permissive grammar can bind their KEYWORD occurrences into optional entry-name slots (RW104A binds the report COLUMN
    // clause's keyword into the report-group entry-name slot), so a position-blind check would refuse conforming CCVS-85
    // programs. They reject only in a position provably a user-word use (IsProvableUserWordPosition).
    private static readonly HashSet<int> CheckedTokenTypes =
    [
        CobolLexer.IDENTIFIER,
        CobolLexer.RAISE, CobolLexer.RAISING, CobolLexer.RESUME,
        CobolLexer.CONDITION, CobolLexer.EC, CobolLexer.STATEMENT,
        // The 2023 logical-operator words (the W3 XOR regating, VCR rows 32/41): admitted to cobolWord as
        // user words below 2023; their keyword occurrences parse through the operator alternative, never a
        // name slot — so, like the EC band, they are position-safe to check everywhere.
        CobolLexer.XOR, CobolLexer.EXCLUSIVE_OR,
        // The 2002 boolean operators (ISO §2023:8.7.2): user words at 85, funnel-0901'd at ≥2002. Their keyword
        // occurrences parse only through the booleanExpression tiers, never a name slot — position-safe.
        CobolLexer.B_AND, CobolLexer.B_OR, CobolLexer.B_XOR, CobolLexer.B_NOT,
        // The 2002 GROUP-USAGE clause word (ISO §2023:13.18.29): a user word at 85, funnel-0901'd at ≥2002.
        // Its keyword occurrence parses only through groupUsageClause, never a name slot — position-safe.
        CobolLexer.GROUP_USAGE,
        // The 2002 file-sharing §2023:8.9-reserved words (SHARING/RETRY/UNLOCK): user words at 85, 0901'd ≥2002.
        // Keyword occurrences parse only through the gated sharing/lock rules, never a name slot.
        CobolLexer.SHARING, CobolLexer.RETRY, CobolLexer.UNLOCK,
        // The X3.23-1985 notInGrammar 85-acceptance words (VCR Table 7 rows 7.15–7.18): '85-reserved, user
        // words at later editions per the §2023:8.9 table (RERUN/ENTER free ≥2002, DEBUGGING ≥2014, the rest
        // ≥2023). Their keyword occurrences parse through dedicated rules, never a name slot.
        CobolLexer.FACTORY,   // §2023:11.4 (2002+): keyword slots are factoryParagraph/END FACTORY/FACTORY OF only — position-blind safe
        CobolLexer.OVERRIDE,  // §2023:11.7 (2002+): the METHOD-ID attribute slot is a direct token — position-blind safe
        CobolLexer.GET, CobolLexer.PROPERTY, CobolLexer.INTERFACE,   // §2023:11.6/§2023:11.7/§2023:13.18.42 (2002+): keyword slots are direct tokens — position-blind safe. IMPLEMENTS is §2023:8.10 context-sensitive: NEVER here.
        CobolLexer.PROTOTYPE, // §2023:11.5 (2002+): the keyword occurs only in the functionIdParagraph `IS PROTOTYPE` tail — a direct token, never a name slot — position-blind safe
        CobolLexer.CONSTANT,  // §2023:13.10/§2023:13.18.15 (2002+): keyword slots are the constantEntryBody head and `CONSTANT RECORD` — direct tokens, never a name slot — position-blind safe
        CobolLexer.AS,        // §2023:13.10 (2002+): the sole keyword slot is the constantEntryBody `AS` — a direct token, never a name slot — position-blind safe
        CobolLexer.PROGRAM_POINTER,  // §2023:13.18.60 (2002+): the sole keyword slot is the programPointerUsage head — a direct token — position-blind safe
        CobolLexer.FUNCTION_POINTER, // §2023:13.18.60 (2014+): the sole keyword slot is the functionPointerUsage head — a direct token — position-blind safe
        CobolLexer.RERUN, CobolLexer.ENTER, CobolLexer.EVERY, CobolLexer.CLOCK_UNITS,
        CobolLexer.DEBUGGING, CobolLexer.REFERENCES, CobolLexer.PROCEDURES,
    ];

    /// <summary>A paragraph-name or a section-name may be written in digits alone (§2023:8.3.2.2: every other user-defined word
    /// "shall contain at least one basic letter or extended letter"), and such a name reaches the tree as an integer token, never
    /// as a <c>cobolWord</c>. It is a COBOL word all the same, so the length limit is asked of it here, its definition, its
    /// references and their qualifier alike.</summary>
    private void CheckProcedureName(CobolParserCore.ProcedureNameContext ctx)
    {
        foreach (var digits in ctx.INTEGERLIT()) CheckNumericName(digits.Symbol);
    }

    /// <summary>COBOL1567 for a COBOL word longer than the edition lets one be (§2023:8.3.2.1), once a distinct word.</summary>
    private void CheckWordLength(Antlr4.Runtime.IToken word)
    {
        string raw = word.Text;
        int max = CobolWordRule.MaxLength(Edition.Year);   // ONE ceiling — the directive stages share it
        if (CobolCharacterRepertoire.LengthInCharacters(raw) > max && (_overlongWords ??= []).Add(CobolNames.Fold(raw)))
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.WordLengthExceeded.Code,
                DiagnosticSeverity.Error, DiagnosticCatalog.WordLengthExceeded.Id,
                CobolWordRule.LengthViolation(raw, Edition.Year)!, "", Edition.Cite("§1985:IV.4.2.2.1", "ISO §2023:8.3.2.1",
                    y2002: "ISO §2002:8.3.1.1",
                    y2014: "ISO §2014:8.3.1.1")));
    }

    /// <summary>The length limit of a procedure-name written in digits alone, an integer token no <c>cobolWord</c> carries. A word the
    /// client wrote into an expansion's text is the written tree's to judge.</summary>
    public void CheckNumericName(Antlr4.Runtime.IToken digits)
    {
        if (!clientWritten.Contains(digits)) CheckWordLength(digits);
    }

    /// <summary>
    /// The §2023:8.9 reserved-word funnel: every user-defined word reaches the tree through the <c>cobolWord</c> rule — IDENTIFIER
    /// plus the allowlisted context-keyword tokens — so ONE text-based check here covers 2023-new words that lex as IDENTIFIER
    /// (COMMIT, FINALLY, …) AND the EC-band tokens the 2023 edition reserves (RAISE/RAISING/RESUME/CONDITION/EC). The grammar stays
    /// a permissive superset ("legal user word at every edition"); this gate enforces per edition: position-blind for
    /// <see cref="CheckedTokenTypes"/>, position-AWARE for every other allowlisted context keyword
    /// (<see cref="IsProvableUserWordPosition"/>). Only high-confidence rows reject (<see cref="ReservedWordSet.RejectsAt"/>);
    /// severity routes through <see cref="EditionSeverityPolicy"/> (error strict / warning permissive, the 0901 band row).
    /// </summary>
    private void CheckCobolWord(CobolParserCore.CobolWordContext ctx)
    {
        // §2023:8.3.2.1 word-length ceiling — a COBOL word is "not more than 63 characters" at COBOL-2023; the
        // limit was 31 in 2002/2014 and 30 in 1985 (E.3.3 item 11: a 2023 RELAXATION — the OPPOSITE direction
        // from a new-feature introduction gate, so it is NOT a 0900 construct). Fire below 2023 for 32–63-char
        // words, and at EVERY edition for >63 (a hard cap). Checked for every COBOL word regardless of role
        // (reserved words are all short — only user-defined words reach the limit); deduped per distinct word.
        // A word the CLIENT wrote into an expansion's text (an actual, the renamed header) is the written tree's to judge, where the
        // client wrote it: this walk of the expansion's text must not report it again at the EXPANDS entry.
        if (clientWritten.Contains(ctx.Start)) return;
        CheckWordLength(ctx.Start);
        // §2023:8.3.2.1's OTHER half — the word CHARACTER SET (fix-queue R02; the underscore's 2002 gate, the extended
        // letters' 2002 gate and Annex B.3) — is asked of every word the LEXER produced, in
        // WordCharacterScreen (Frontend), not here: this funnel walks the parse tree and so never ran on a source
        // that does not parse.
        if (!CheckedTokenTypes.Contains(ctx.Start.Type) && !VersionConformancePass.IsProvableUserWordPosition(ctx))
            return;
        string word = CobolNames.UpperFold(ctx.Start.Text);
        // A BARE word argument of a function reference may be a §15 PHRASE WORD (FIND-STRING ANYCASE,
        // CONVERT HEX/NAT/ANUM/BYTE, MODULE-NAME CURRENT/ACTIVATING/NESTED/STACK/TOP-LEVEL, …) — a use OF
        // the reserved word, not a user-defined-word use (§2023:8.4.3.2.3 SR8 + the per-function §15 argument
        // rules; the EXCEPTION-OBJECT precedent below). The position is NOT provable: only the sole-word
        // shape skips — a subscripted/qualified/compound argument is provably an operand and stays
        // funneled, and a genuine data-item collision is still caught at its DECLARATION slot.
        if (VersionConformancePass.IsBareFunctionArgumentWord(ctx))
            return;
        // ⛔ NO KEYWORD SLOT IS EXEMPTED HERE, AND THE ABSENCE IS THE DESIGN. This method
        // carries no LADDER of `ctx.Parent is …Context` arms (ENTRY-CONVENTION, CALL AS NESTED, the SPECIAL-NAMES
        // LOCALE clause, ALPHABET IS LOCALE, PICTURE LOCALE, CHARACTER CLASSIFICATION) or ancestor walk over
        // SET LOCALE — each would say "this cobolWord is the general format's own keyword, not a name". A keyword
        // standing where its format prints it is a use OF the word (ISO §2023:5.2.2 / §2023:5.2.3), outside §2023:8.3.2.1 SR1
        // entirely; but a list of the places that happens is exactly what forgets `SORT … WITH DUPLICATES IN ORDER`.
        // Those keywords parse as `formatWord` — IDENTIFIER, never cobolWord —
        // so this funnel does not meet them BY CONSTRUCTION, and the next general format that spells a keyword by
        // text needs no C# here (`FormatWordDriftTests` fails if it borrows cobolWord instead).
        // ⚠ A ladder would also be WRONG in two slots: it would exempt ENTRY-CONVENTION's entry-convention-name-1 and the
        // LOCALE clause's external-locale-name-1, which are SYSTEM-NAMES (§2023:8.3.2.3.1) — and §2023:8.3.2.1 SR1 forbids
        // a reserved word as a system-name exactly as it does as a user-defined word. They reach the funnel.
        // What remains below is not position-keyed.
        // EXCEPTION-OBJECT ANYWHERE INSIDE A STATEMENT is a reference to the PREDEFINED OBJECT REFERENCE
        // (§2023:8.4.3.6), never a user-defined word: §2023:8.4.3.6.3 SR2 declares the name ("implicitly described as
        // class object and category object reference, as an external data item, and as a universal object
        // reference") and the §2023:8.9 reservation is exactly what makes the reference unambiguous — a program
        // CANNOT have defined a word with this spelling, so there is no user-defined word to complain about.
        // ⛔ THIS IS NOT A POSITION WALK (an `objectReference` / SET-statement ancestor), which would be a
        // THIRD opinion about what the name is, narrowed to the one statement that could bind it — so
        // `MOVE U TO EXCEPTION-OBJECT` and `IF EXCEPTION-OBJECT = NULL` would each draw "'EXCEPTION-OBJECT' is a
        // reserved word and cannot be used as a user-defined word" beside "'EXCEPTION-OBJECT' is not
        // defined", a pair of contradictory falsehoods. The RESOLVER knows the register
        // (ReferenceResolver → ExceptionObjectPlace) and the receiving chokepoint screens §2023:8.4.3.6.3 SR1, so
        // every statement position is bound by rule and the funnel has nothing to add.
        // A DECLARATION still keeps the funnel: the walk stops at the enclosing statement, and a data
        // description entry has none — which is what must reject `01 EXCEPTION-OBJECT PIC X.`
        if (OoBinder.OoIsExceptionObject(ctx.Start.Text, _cobolWords))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A DEBUG-* occurrence INSIDE A STATEMENT is a reference to the X3.23-1985 DEBUG-ITEM REGISTER family, never a
        // user-defined word (§1985:XV.1.3.2: "The names of the subordinate data items in DEBUG-ITEM are also reserved
        // words"; VCR Table 7 row 7.17). The binder rules on every such reference: inside a debugging section under WITH
        // DEBUGGING MODE it resolves to a DebugRegisterPlace; anywhere else it is §1985:XV.3.2.3 SR11's violation, reported
        // once as COBOL6442 (NameResolution, StatementBinder). Without the mode a debugging section's body is a comment
        // and never gets here. Flagging it here as well told the user a reserved word was misused as a user-defined word,
        // beside the binder's report (kb/Work PB7396).
        // ⛔ ONLY AS A REFERENCE: a DECLARATION (`02 DEBUG-NAME PIC X.`) has no enclosing statement and keeps the
        // funnel, because DEBUG-NAME and its family are reserved at COBOL-85: the register
        // exempts the reference, never a user-defined word of the same spelling.
        if (word.StartsWith("DEBUG-", StringComparison.Ordinal))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A RESERVE's word is barred from the user-defined words alone (§2023:7.3.10.4 GR5), so a system-name may be it.
        if (VersionConformancePass.IsSystemNamePosition(ctx) && _cobolWords.Reserved.Contains(word)) return;
        FlagReservedUserWord(word, ctx.Start);
    }

    /// <summary>⛔ THE ONE §2023:8.9 reserved-word report — both checks that can meet a user-defined word call it, so the
    /// message, the code, the once-per-word suppression and the severity have a
    /// single definition.
    /// <para>The severity routes through the ONE policy and the VERDICT is COMPUTED from the word's own
    /// reservation interval, never asserted here. Hard-coding <c>Removed</c> would make <c>--permissive</c> accept a
    /// RE-RESERVED word (RECEIVE, END-RECEIVE) as a user-defined word at COBOL-85, where the '85
    /// communication module reserves it and no conforming '85 program could contain one — a not-yet-introduced construct gets
    /// no migration leniency.</para></summary>
    /// <para><paramref name="word"/> is the Annex C fold the reservation is looked up by and the once-per-word key;
    /// <paramref name="token"/> is the word's token. Its spelling (<c>CobolKeywords.Spelling</c> of the SOURCE's extent,
    /// <c>WrittenSource.Of</c>: the letters the source writes, the basic ones upper-cased; a synonym the lexer retyped to its
    /// original's keyword token carries the original's text) is read only once the word is rejected, so a
    /// word the funnel accepts allocates nothing; the message names it (a word
    /// a <c>&gt;&gt;COBOL-WORDS RESERVE</c> made reserved, written <c>CAFÉ</c>, was named by its fold, <c>'CAFé'</c>).</para>
    /// <para>⛔ A KEYWORD TOKEN IS ASKED OF <see cref="ReservedWordSet.KeywordToken"/>, NOT OF THE SET'S DE-RESERVATIONS.
    /// The lexer's retype has already applied the directive to it: a de-reserved word is an
    /// <c>IDENTIFIER</c>, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5) is its original's keyword token carrying the
    /// original's text, the original the synonym STANDS FOR and so is reserved with (ISO §2023:7.3.10.4 GR2,
    /// GR4; §2023:8.3.2.1 SR1). The suppression of a SUBSTITUTE'd original (literal-4, a user-defined word now, GR4) is the
    /// right answer for the word the source writes as an <c>IDENTIFIER</c> and the wrong one for the synonym that replaced
    /// it: asking it of the original's text read <c>01 RCV</c> after <c>SUBSTITUTE "RECEIVE" BY "RCV"</c> as a user word.
    /// The view keeps the RESERVE layer (GR5), which names words the lexer may well have a token for (REMARKS, PACKED).
    /// The parser's gate reads the generated table through the same once-only rule
    /// (<c>CobolParserCoreBase.userWordHere</c>).</para>
    /// <para>A synonym the gate ADMITTED (<c>--permissive</c> restoring the pre-removal reading of a word §2023:8.9 took away) is
    /// an <c>IDENTIFIER</c> whose text is still the original's, and is the same synonym: when the suppression alone is what
    /// stops the original rejecting, the source's own spelling says whether the token is the freed original or its synonym
    /// (<see cref="CobolWordsMap.SynonymOf"/>). The common case allocates nothing.</para>
    private void FlagReservedUserWord(string word, Antlr4.Runtime.IToken token)
    {
        var reserved = token.Type == CobolLexer.IDENTIFIER && !IsSynonymOfAFreedWord(word, token)
            ? _reservedWords : _reservedWords.KeywordToken;
        if (!reserved.RejectsAt(word, Edition.Year) || !(_flaggedWords ??= []).Add(word)) return;
        VersionConformancePass.ReportReservedWord(Edition, Sink, reserved, word,
            ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), _cobolWords, Edition.Year));
    }

    /// <summary>True when <paramref name="token"/>, an <c>IDENTIFIER</c> whose Annex C fold is <paramref name="word"/>, is the
    /// SYNONYM of a word this compilation group's suppression freed (SUBSTITUTE literal-4 to literal-5) rather than the freed
    /// word itself: only a suppressed word §2023:8.9 reserves can be asked, so the source spelling is read for it alone.</summary>
    private bool IsSynonymOfAFreedWord(string word, Antlr4.Runtime.IToken token)
        => !_reservedWords.RejectsAt(word, Edition.Year) && _reservedWords.KeywordToken.RejectsAt(word, Edition.Year)
           && _cobolWords.SynonymOf(CobolKeywords.Spelling(WrittenSource.Of(token))) is not null;

    /// <summary>The generated <c>reservedGatedWord</c> rule keeps a reservation-gated
    /// word parseable in a USER-DEFINED-WORD slot (a declaration, or a procedure-name reference) at the editions where
    /// §2023:8.9 reserves it, precisely so this funnel can NAME the word — it bypasses cobolWord entirely, so the §2023:8.9
    /// check must meet it here.
    /// <para>⛔ SLOT-LIST-FREE AND WORD-LIST-FREE BY CONSTRUCTION. The check hangs on the SHARED RULE, not on
    /// the slots that use it: every use of <c>reservedGatedWord</c> is a user-defined-word slot by construction (the
    /// rule exists only to re-admit a word §2023:8.9 forbids as a user-defined word, so its presence in the tree IS
    /// the §2023:8.3.2.1 rule-1 violation), which is why <c>dataName</c>, <c>programName</c> and <c>procedureName</c> all
    /// get their 0901 from this one check, and why the next such slot needs no C# at all. Every alternative of the rule is a
    /// SINGLE token, so the subrule's own text IS the word.</para>
    /// <para>FILLER is deliberately NOT reached: it is a separate <c>dataName</c> alternative, and not a
    /// user-defined word at all.</para>
    /// <para>The one SYSTEM-NAME slot that offers the rule, <c>computerName</c>, takes it only where §2023:8.9
    /// leaves the word free (<c>gatedWordFreeHere</c>), so it never reaches this gate; §2023:8.3.2.1 SR1 bars a reserved word
    /// from a system-name too, so the check would be right there as well.</para></summary>
    private void CheckReservedGatedWord(CobolParserCore.ReservedGatedWordContext ctx)
    {
        FlagReservedUserWord(CobolNames.UpperFold(ctx.GetText()), ctx.Start);
    }
}
