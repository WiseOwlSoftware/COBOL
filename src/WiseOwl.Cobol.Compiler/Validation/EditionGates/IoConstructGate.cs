// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolIO.g4</c>: FILE-CONTROL and I-O-CONTROL, the file statements, SORT, and STRING, UNSTRING
/// and INSPECT.
/// <para>A file-control clause is asked on its presence, not on <c>FileModel</c>: the model of a file whose SELECT is refused is
/// discarded, and the clause's edition with it. READ PREVIOUS, READ ADVANCING ON LOCK, START FIRST/LAST and START WITH LENGTH are
/// phrases of the statement, whatever the file's organization and access mode, so they are recognised too.</para></summary>
internal sealed class IoConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.MultipleFileClauseContext>(CheckMultipleFileClause);
        map.On<CobolParserCore.ApplyCommitClauseContext>(CheckApplyCommitClause);
        map.On<CobolParserCore.PaddingCharacterClauseContext>(CheckPaddingCharacterClause);
        map.On<CobolParserCore.WriteBeforeAfterContext>(CheckWriteBeforeAfter);
        map.On<CobolParserCore.InspectConvertingPhraseContext>(CheckInspectConvertingPhrase);
        map.On<CobolParserCore.RelativeKeyClauseContext>(CheckRelativeKeyClause);
        map.On<CobolParserCore.UnstringStatementContext>(CheckUnstringStatement);
        map.On<CobolParserCore.OpenFileSpecContext>(CheckOpenFileSpec);
        map.On<CobolParserCore.CloseOptionContext>(CheckCloseOption);
        map.On<CobolParserCore.RerunClauseContext>(CheckRerunClause);
        map.On<CobolParserCore.SharingClauseContext>(CheckSharingClause);
        map.On<CobolParserCore.LockModeClauseContext>(CheckLockModeClause);
        map.On<CobolParserCore.FileCollatingSequenceClauseContext>(CheckFileCollatingSequenceClause);
        map.On<CobolParserCore.AssignClauseContext>(CheckAssignClause);
        map.On<CobolParserCore.OrganizationClauseContext>(CheckOrganizationClause);
        map.On<CobolParserCore.AlternateKeySuppressWhenContext>(CheckAlternateKeySuppressWhen);
        map.On<CobolParserCore.RecordKeySourcePhraseContext>(CheckRecordKeySourcePhrase);
        map.On<CobolParserCore.InputOutputSectionContext>(CheckInputOutputSection);
        map.On<CobolParserCore.UnlockStatementContext>(CheckUnlockStatement);
        map.On<CobolParserCore.DeleteFileStatementContext>(CheckDeleteFileStatement);
        map.On<CobolParserCore.OpenStatementContext>(CheckOpenStatement);
        map.On<CobolParserCore.InspectStatementContext>(CheckInspectStatement);
        map.On<CobolParserCore.RewriteStatementContext>(CheckRewriteStatement);
        map.On<CobolParserCore.WriteStatementContext>(CheckWriteStatement);
        map.On<CobolParserCore.RecordFromPhraseContext>(CheckRecordFromPhrase);
        map.On<CobolParserCore.SortStatementContext>(CheckSortStatement);
        map.On<CobolParserCore.SortCollatingPhraseContext>(CheckSortCollatingPhrase);
        map.On<CobolParserCore.RetryPhraseContext>(CheckRetryPhrase);
        map.On<CobolParserCore.RecordLockPhraseContext>(CheckRecordLockPhrase);
        map.On<CobolParserCore.ReadIgnoringLockContext>(CheckReadIgnoringLock);
        map.On<CobolParserCore.StartStatementContext>(CheckStartStatement);
        map.On<CobolParserCore.StartWithLengthContext>(CheckStartWithLength);
        map.On<CobolParserCore.StartKeyPhraseContext>(CheckStartKeyPhrase);
        map.On<CobolParserCore.ReadDirectionContext>(CheckReadDirection);
        map.On<CobolParserCore.ReadAdvancingOnLockContext>(CheckReadAdvancingOnLock);
        map.On<CobolParserCore.StringStatementContext>(CheckStringStatement);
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
    /// (<c>ApplyCommitBinder.BindApplyCommitClause</c>); this gate only names the edition.</summary>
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

    /// <summary>Whether an UNSTRING sending operand, whichever alternative it is, is written with a reference
    /// modifier. A <c>refModPart</c> of a function call or an inline invocation is always the result's reference
    /// modifier (an argument list is a <c>subscriptPart</c>; <c>IntrinsicBinder.FinishIntrinsic</c>).</summary>
    private static bool IsReferenceModified(CobolParserCore.SendingIdentifierContext sender) =>
        sender.dataReference() is { } data ? ReferenceResolver.ReadWritten(data).IsReferenceModified
        : sender.functionCall() is { } call ? call.refModPart().Length > 0
        : sender.inlineMethodInvocation() is { } invocation && invocation.refModPart().Length > 0;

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

    /// <summary>RERUN (I-O-CONTROL) — the '85 checkpoint hint, deleted 2002. At 85 the integer-1 RECORDS form writes its
    /// rerun information and the other forms have no effect.</summary>
    private void CheckRerunClause(CobolParserCore.RerunClauseContext ctx)
    {
        Check(Constructs.RerunRemoved2002, "the I-O-CONTROL RERUN clause");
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

    /// <summary>An INPUT-OUTPUT SECTION with no file-control-entry: the section without FILE-CONTROL and the
    /// paragraph without an entry are ISO/IEC 1989:2002's brackets (§2023:12.4.2, §2023:12.4.4.2); X3.23-1985 prints FILE-CONTROL
    /// unbracketed and its entry in braces (§1985:IV.6.2.3.1, §1985:VII.2.2.2). Fires once per written section.</summary>
    private void CheckInputOutputSection(CobolParserCore.InputOutputSectionContext ctx)
    {
        if (ctx.fileControlParagraph() is not { } fileControl || fileControl.fileControlClauseGroup().Length == 0)
            Check(Constructs.FileControlEntryOptional2002, "an INPUT-OUTPUT SECTION with no file-control-entry");
    }

    /// <summary>UNLOCK (ISO §2023:14.9.47) — a COBOL-2002 introduction.</summary>
    private void CheckUnlockStatement(CobolParserCore.UnlockStatementContext ctx) =>
        Check(Constructs.UnlockStatement2002, "the UNLOCK statement");

    /// <summary>DELETE FILE (ISO 2023 §2023:14.9.10 Format 2) — a COBOL-2023 introduction. Recognition-based so a
    /// below-2023 DELETE FILE names its edition even when the file is undeclared (the binder returns a
    /// BoundUnsupported before a BoundKeyedDeleteFile — the bound-arm dropped it).</summary>
    private void CheckDeleteFileStatement(CobolParserCore.DeleteFileStatementContext ctx) =>
        Check(Constructs.DeleteFile2023, "the DELETE FILE statement");

    /// <summary>OPEN … SHARING (ISO §2023:14.9.27) — a COBOL-2002 introduction. Fires ONCE per OPEN even when several
    /// openClauses carry SHARING: the gate answers "does this statement use a post-85 construct", one edition
    /// diagnostic per statement, so the Any-over-the-groups is deliberate. It is NOT a claim that the phrase is
    /// statement-scoped — since each group's phrase binds to its own <c>BoundOpenFile</c>.</summary>
    private void CheckOpenStatement(CobolParserCore.OpenStatementContext ctx)
    {
        if (ctx.openClause().Any(c => c.sharingPhrase() is not null))
            Check(Constructs.FileSharingClause2002, "the OPEN SHARING phrase");
    }

    /// <summary>INSPECT BACKWARD (ISO §2023:14.9.22.2; VCR row 77) — a COBOL-2023 introduction.</summary>
    private void CheckInspectStatement(CobolParserCore.InspectStatementContext ctx)
    {
        if (ctx.BACKWARD() is not null)
            Check(Constructs.InspectBackward2023, "INSPECT BACKWARD");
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
}
