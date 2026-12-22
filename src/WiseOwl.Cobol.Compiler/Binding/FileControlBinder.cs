// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using WiseOwl.Cobol.Runtime;
using Core = CobolParserCore;

/// <summary>
/// The binder of one source element's FILES (DESIGN-architecture-review §8.3 (1)): the INPUT-OUTPUT SECTION's FILE-CONTROL paragraph, whose SELECT entries (§2023:12.4.5) it captures into
/// <see cref="FileModel"/>s before the FD records bind, and its I-O-CONTROL paragraph (§2023:12.4.6;
/// <c>FileControlBinder.IoControl.cs</c>), bound against those files; the FILE SECTION's FD and SD entries (§2023:13.4.5, §2023:13.4.6;
/// <c>FileControlBinder.FileSection.cs</c>); and the post-build resolution of every file's clause operands to data items
/// (<c>FileControlBinder.Resolve.cs</c>). The data binder constructs one per unit
/// (<see cref="DataBinder.FileControl"/>) and drives it from its declaration half; the files it declares are the
/// <see cref="FileSlice"/> of <see cref="DataBindState"/> (<see cref="FileSlice.Declared"/>, <c>SymbolTable</c>'s own file-names),
/// where the report section and the file resolution reach them, and it asks the data binder for what is not a file concern: the
/// §2023:8.3.2.2 declaration funnel, the clause-operand screens, the constant readings and the entry walk.
/// </summary>
public sealed partial class FileControlBinder
{
    private readonly DataBinder _host;

    /// <summary>The alphabet-names of each file's COLLATING SEQUENCE clauses, read where they are written
    /// (<see cref="SpecialNamesBinder.WrittenAlphabet"/>) and screened post-build (<see cref="ResolveFileCollating"/>): the
    /// file-level pair by file, alphabet-name-3 by its key-level clause. The model keeps the names as written
    /// (<see cref="FileModel.FileLevelCollating"/>, <see cref="KeyLevelCollatingClause.Alphabet"/>) for the external-file
    /// identity; what they name is the binder's, so no name is looked up again after the clause (docs/rearchitecture/DESIGN-listing.md
    /// section 6.7.1, "Step 6b, slice 4").</summary>
    private readonly Dictionary<FileModel, (CollatingAlphabet? Alnum, CollatingAlphabet? Nat)> _fileLevelAlphabets =
        new(ReferenceEqualityComparer.Instance);

    /// <inheritdoc cref="_fileLevelAlphabets"/>
    private readonly Dictionary<KeyLevelCollatingClause, CollatingAlphabet> _keyLevelAlphabets = new(ReferenceEqualityComparer.Instance);

    /// <summary>Each report-name-1 of an FD's REPORT clause (<see cref="FileModel.ReportNames"/>, which keeps the names as written) and
    /// the word the parser read: the clause's report-name is a reference the symbol table identifies (docs/rearchitecture/
    /// DESIGN-listing.md section 6.7.1, "Step 6b, slice 5"), and the model names no parse context.</summary>
    private readonly Dictionary<ReportClauseName, Core.ReportNameContext> _reportNamesWritten = new(ReferenceEqualityComparer.Instance);

    /// <summary>The report-name of an FD's REPORT clause as the parser read it.</summary>
    internal Core.ReportNameContext WrittenReportName(ReportClauseName clause) => _reportNamesWritten[clause];

    private EditionContext Edition { get; }

    internal FileControlBinder(DataBinder host, EditionContext edition)
    {
        _host = host;
        Edition = edition;
    }

    /// <summary>The SUPPRESS WHEN operands as written, keyed by their clause (captured in <see cref="BindFileControl"/>, read by
    /// <see cref="FileControlBinder.ReadSuppressWhen"/> once the data division's constant-names are declared).</summary>
    private Dictionary<AlternateKeyClause, Core.ValueClauseOperandContext> SuppressWhenOperands { get; } = [];

    /// <summary>The FILE STATUS, RELATIVE KEY, ASSIGN USING and RECORD DEPENDING ON operands as written (captured in
    /// <see cref="BindFileControl"/> and the file description entry): their subscripts,
    /// which any subscript form may write (<see cref="SubscriptedClauseOperand.IdentifiedAtReference"/>), are bound by
    /// <see cref="DataBinder.ResolveClauseOccurrence"/> once the operand resolves.</summary>
    private Dictionary<FileModel, Core.DataReferenceContext> FileStatusWritten { get; } = new(ReferenceEqualityComparer.Instance);

    /// <inheritdoc cref="FileStatusWritten"/>
    private Dictionary<FileModel, Core.DataReferenceContext> RelativeKeyWritten { get; } = new(ReferenceEqualityComparer.Instance);

    /// <inheritdoc cref="FileStatusWritten"/>
    private Dictionary<FileModel, Core.DataReferenceContext> AssignUsingWritten { get; } = new(ReferenceEqualityComparer.Instance);

    /// <inheritdoc cref="FileStatusWritten"/>
    private Dictionary<FileModel, Core.DataReferenceContext> DependingWritten { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Bind the FILE-CONTROL paragraph's SELECT clauses into <see cref="FileModel"/>s (assign target,
    /// organization, access mode, OPTIONAL, FILE STATUS). The FD records attach in <see cref="BindFileSection"/>.
    /// A unit carries at most ONE environment division: an OO definition's synthetic unit (<c>OoDriver.OoReparent</c>)
    /// carries only its own, and a class definition's configuration reaches its factory and instance definitions by
    /// inheritance (<see cref="ConfigurationStep"/>), never as a second division.</summary>
    internal void BindFileControl(Core.ProgramUnitContext program)
    {
        if (program.environmentDivision() is not { } env
            || env.inputOutputSection()?.fileControlParagraph() is not { } fc) return;
        // A class-level input-output section (the class definition's own binder binds it, OoDriver.BindClassData) is
        // outside §2023:12.4.5.2's "factory, function, object, or program" and is forbidden by §2023:12.4.3 SR1, so SR2
        // and SR3 do not screen its entries.
        bool screened = env.Parent is not Core.ClassDefinitionContext;
        foreach (var grp in fc.fileControlClauseGroup())
        {
            using var _ = Edition.At(grp);
            if (grp.fileName()?.GetText() is not { } name) continue;
            // ISO §2023:12.4.5.2 SR2 — one SELECT per file-name. The first entry stands: binding the second would
            // REPLACE it in the file-name table, so the program would silently run against the last ASSIGN target.
            if (screened && _host.Symbols.Declared.IsSelected(name))
            {
                Edition.Error(DiagnosticCatalog.FileNameSelectedTwice, $"file-name '{name}' is specified in a second "
                    + "SELECT clause; "
                    + Edition.Edition.CiteRule(
                        "§1985:VII.2.3.3 SR2: \"Each file-name in the Data Division must be specified only once in the FILE-CONTROL paragraph.\"",
                        "§2023:12.4.5.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\"",
                        y2002: "§2002:12.3.4.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\"",
                        y2014: "§2014:12.4.4.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\""));
                continue;
            }
            var file = new FileModel { CobolName = name, SelectName = name, WrittenName = CobolWordRule.WrittenSpelling(grp.fileName(), name), HasSelect = true, Optional = grp.OPTIONAL() is not null };
            // The entry's OWN position: §2023:12.4.5.1's required members and §2023:12.4.5.2 SR10 are violated by the
            // ABSENCE of a clause, so there is nothing else to point at.
            file.EntryAt = Edition.Cursor;
            Core.AccessModeClauseContext? accessAt = null;   // the ACCESS MODE clause cursor for §2023:12.4.5.5.2 SR2, below
            Core.FileReserveClauseContext? reserveAt = null;   // the RESERVE clause cursor for §2023:12.4.5.2 SR12, below
            if (file.Optional) file.BeyondAssign.Add(("OPTIONAL", file.EntryAt));
            foreach (var clauses in grp.fileControlClauses())
            {
                if (clauses.assignClause() is null)
                {
                    using var beyond = Edition.At(clauses);
                    file.BeyondAssign.Add((WrittenSource.Of(clauses), Edition.Cursor));   // §1985:XI.2.3.3 SR2's subject
                }
                // ISO §2023:12.4.5.3 GR3 — BOTH phrases of the ASSIGN clause, on both general-format arms
                // (`ASSIGN TO? assignTarget (USING dataReference)?` and the bare `ASSIGN USING dataReference`).
                // GR3 a is the static TO-phrase association; GR3 b is dynamic file assignment (§2023:9.1.21) and applies
                // "when the USING phrase of the ASSIGN clause is specified" with NO condition on the TO phrase, so
                // both are captured and the runtime lets the USING content win at each OPEN/SORT/MERGE. Reading only
                // assignTarget() would drop the USING operand entirely AND leave a bare-USING file's target defaulted to
                // the FILE-NAME, so its records would land in `<file-name>.txt`.
                if (clauses.assignClause() is { } asg)
                {
                    file.AssignWritten = true;
                    // The TO phrase is a LIST (§2023:12.4.5.1's ellipsis); which lists are allowable and what one names
                    // is the §2023:12.4.5.2 SR5 determination, read in ONE place (AssignTargetRule, DOC-A.1-71).
                    file.AssignTarget = asg.assignTarget() is { Length: > 0 } tgts
                        ? AssignTargetRule.Resolve(Edition, _host.LiteralEnv, tgts, file)
                        : "";   // bare `ASSIGN USING …`: no device-name-1/literal-1 exists — UNASSOCIATED until an OPEN
                    if (asg.dataReference() is { } dyn)
                    {
                        file.AssignUsingOperand = _host.ClauseDataNameSubscripted(dyn, "ASSIGN USING",
                            SubscriptedClauseOperand.AssignUsing, _host.OperandSubscriptRule("", "", "", "")).Name;
                        AssignUsingWritten[file] = dyn;
                        using var __ = Edition.At(dyn);
                        file.AssignUsingAt = Edition.Cursor;   // §2023:12.4.5.2 SR7 reports here, from ResolveFiles
                    }
                }
                else if (clauses.organizationClause() is { } org) { file.Organization = MapOrganization(org); file.OrganizationWritten = true; }
                else if (clauses.accessModeClause() is { } acc) { file.AccessMode = MapAccessMode(acc); file.AccessModeWritten = true; accessAt = acc; }
                // The base word PLUS its IN/OF qualifiers (`SQ-FS4-STATUS OF STATUS-GROUP`, SQ133A): a raw
                // GetText() would glue the qualifier into the lookup key, and keeping the base word ALONE
                // would resolve the first same-named declaration in order.
                else if (clauses.fileStatusClause()?.dataReference() is { } fs)
                {
                    FileStatusWritten[file] = fs;
                    file.FileStatusOperand = _host.ClauseDataNameSubscripted(fs, "FILE STATUS", SubscriptedClauseOperand.FileStatus, _host.OperandSubscriptRule("", "", "\"Data-name-1 shall not be subscripted\" (ISO §2014:12.4.4.7.2 SR1)", "\"Data-name-1 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.8.3 SR1)")).Name;
                    using var __ = Edition.At(fs);
                    file.FileStatusAt = Edition.Cursor;   // where its post-build resolution reports
                }
                else if (clauses.recordKeyClause() is { } rkc)                                                       // ISO §2023:12.4.5.12
                {
                    // ⛔ THE CLAUSE HAS TWO KEY FORMS — §2023:12.4.5.12.2's brace — and each is captured by its own
                    // arm, the SOURCE form FIRST, so neither can fall through this chain unread (PB1099): a null dataReference() taken alone would skip the clause and leave the file KEYLESS.
                    if (rkc.recordKeySourcePhrase() is { } rks)
                    {
                        file.RecordKeySource = CaptureRecordKeySource(rks, "RECORD KEY", SubscriptedClauseOperand.RecordKey, _host.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:12.4.4.11.2 SR1)", "\"Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.12.3 SR1)"));
                        file.RecordKeyOperand = new WrittenDataName(file.RecordKeySource.Name);
                        using var __ = Edition.At(rks.recordKeyName());
                        file.RecordKeyAt = Edition.Cursor;
                    }
                    else if (rkc.dataReference() is { } rk)
                    {
                        (file.RecordKeyOperand, file.RecordKeySubscripts) = _host.ClauseDataNameSubscripted(rk, "RECORD KEY", SubscriptedClauseOperand.RecordKey, _host.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:12.4.4.11.2 SR1)", "\"Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.12.3 SR1)"));
                        using var __ = Edition.At(rk);
                        file.RecordKeyAt = Edition.Cursor;   // §2023:12.4.5.12.3 reports here, from ResolveFiles
                    }
                }
                else if (clauses.alternateKeyClause() is { } ak)                                                     // ISO §2023:12.4.5.6
                {
                    // The SAME two-form choice as its prime-key twin above, taken in the SAME order and for the
                    // same reason — §2023:12.4.5.6.2 prints the identical brace group, and Annex A.3 item 40 names
                    // both clauses in one sentence, so one omission here would be the two-arm defect shape
                    // (feedback_two_arm_dispatch) on a clause that literally IS the other arm.
                    var aks = ak.recordKeySourcePhrase();
                    if (aks is not null || ak.dataReference() is not null)
                    {
                        var source = aks is null ? null : CaptureRecordKeySource(aks, "ALTERNATE RECORD KEY", SubscriptedClauseOperand.AlternateRecordKey, _host.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:12.4.4.5.2 SR1)", "\"Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.6.3 SR1)"));
                        var (an, asub) = source is null ? _host.ClauseDataNameSubscripted(ak.dataReference(), "ALTERNATE RECORD KEY", SubscriptedClauseOperand.AlternateRecordKey, _host.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:12.4.4.5.2 SR1)", "\"Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.6.3 SR1)"))
                            : (new WrittenDataName(source.Name), (IReadOnlyList<int>)[]);
                        using var __ = Edition.At(aks?.recordKeyName() ?? (Antlr4.Runtime.ParserRuleContext)ak.dataReference());
                        var clause = new AlternateKeyClause
                        {
                            Operand = an, Subscripts = asub, Duplicates = ak.DUPLICATES() is not null, Source = source,
                            At = Edition.Cursor,   // §2023:12.4.5.6.3 reports here, from ResolveFiles
                        };
                        file.AlternateKeyNames.Add(clause);
                        // §2023:12.4.5.6.2 SUPPRESS WHEN literal-1 — captured AS WRITTEN and read post-build by
                        // ReadSuppressWhen: a constant-name operand is declared in the DATA DIVISION, after this entry.
                        if (ak.alternateKeySuppressWhen()?.valueClauseOperand() is { } sw)
                            SuppressWhenOperands[clause] = sw;
                    }
                }
                else if (clauses.relativeKeyClause()?.dataReference() is { } rlk)
                {
                    RelativeKeyWritten[file] = rlk;
                    file.RelativeKeyOperand = _host.ClauseDataNameSubscripted(rlk, "RELATIVE KEY", SubscriptedClauseOperand.RelativeKey, _host.OperandSubscriptRule("", "", "\"Data-name-1 shall not be subscripted\" (ISO §2014:12.4.4.12.2 SR1)", "\"Data-name-1 shall not be subject to any OCCURS clauses\" (ISO §2023:12.4.5.13.3 SR1)")).Name;   // ISO §2023:12.4.5.13.3 SR3 — outside the record
                    using var __ = Edition.At(rlk);
                    file.RelativeKeyAt = Edition.Cursor;   // §2023:12.4.5.13.3 reports here, from ResolveFiles
                }
                else if (clauses.sharingClause() is { } sh)   // §2023:12.4.5.15 — edition gate: VersionConformancePass ParseArm.VisitSharingClause (14g.4, recognition — fires on the clause's presence, drop-proof on a SELECT error)
                    file.Sharing = MapSharing(sh.sharingMode());
                else if (clauses.lockModeClause() is { } lm)   // §2023:12.4.5.9 — edition gate: VersionConformancePass ParseArm.VisitLockModeClause (14g.4)
                    file.LockMode = MapLockMode(lm);
                else if (clauses.fileCollatingSequenceClause() is { } col)   // §2023:12.4.5.7 — introduction-gated post-bind; resolved in ResolveFileCollating
                    CaptureFileCollating(file, col);
                // PADDING CHARACTER (§1985:VII.2.7, §2002:12.3.4.10; deleted from 2014, VersionConformancePass): literal-1's
                // rule screened as written, data-name-1 resolved and screened post-build (ResolveFiles), and both part of
                // the external file connector's entry identity.
                else if (clauses.paddingCharacterClause() is { } pad)
                {
                    file.Padding = CapturePadding(pad);
                    file.Padding.InEdition = Edition.DialectLevel < 2014;   // deleted from 2014: PaddingCharacterRemoved2014
                }
                // RESERVE clause (ISO §2023:12.4.5.14) — integer-1 is the connector's input-output area count
                // (§2023:12.4.5.14.3 GR1, "If the RESERVE clause is specified, the number of input-output areas allocated
                // is equal to the value of integer-1"): the emitter tells the connector
                // (FileRegistrationEmitter.EmitReserveRegistration), whose reader, writer or store handle allocates them.
                // It is also part of an external file connector's entry identity — §2023:12.4.5.3 GR1d, "The same value
                // for integer-1 in the RESERVE clause" (the EC-EXTERNAL-FILE-MISMATCH fingerprint).
                // The areas are one host buffer, so integer-1 above IoAreaSizing.MaxInputOutputAreas is refused
                // (COBOL2897, §2023:4.2.15: "A conforming implementation may place such limits").
                else if (clauses.fileReserveClause() is { } res)
                {
                    using var rsv = Edition.At(res);
                    reserveAt = res;
                    file.ReserveAreas = _host.IntegerOperands.IntegerOperandValue(res.integerOperand(), $"file '{name}' RESERVE clause")
                        ?? IntegerOperandConstants.RecoveredIntegerOperand;
                    if (file.ReserveAreas > WiseOwl.Cobol.Runtime.IO.IoAreaSizing.MaxInputOutputAreas)
                    {
                        Edition.Error(DiagnosticCatalog.ReserveAreasBeyondLimit,
                            $"file '{name}': RESERVE {file.ReserveAreas} AREAS exceeds this implementation's limit of "
                            + $"{WiseOwl.Cobol.Runtime.IO.IoAreaSizing.MaxInputOutputAreas} input-output areas ("
                            + Edition.Edition.CiteRule("§1985:VII.2.9.3 GR1, which makes the number of input-output areas allocated equal to integer-1",
                                "§2023:4.2.15",
                                y2002: "§2002:3.1.13",
                                y2014: "§2014:3.2.14") + ")");
                        file.ReserveAreas = IntegerOperandConstants.RecoveredIntegerOperand;
                    }
                }
                // RECORD DELIMITER clause (§1985:VII.2.8, §2023:12.4.5.11). The operand is STANDARD-1
                // or an implementor-name, and the two arms take two dispositions:
                // · STANDARD-1 is DECLINED, ACCEPT-INERT, and diagnosed by name (COBOL1778): Annex A.3 item 26 and §1985:C.3
                //   make it a reel-device element, §2023:12.4.5.11.4 GR2 puts it on a tape drive, and this implementation
                //   provides none. The file keeps the implementor's method (§2023:12.4.5.11.4 GR5, A.1 item 151).
                // · An implementor-name selects "that associated with implementor-name-1 by the implementor" (§1985:VII.2.8.4
                //   GR3; §2023:12.4.5.11.4 GR4 for feature-name-1), and the ONE table of the names is RecordDelimiterNames.
                //   A word it does not hold is no implementor-name and is refused (COBOL7598). The method is APPLIED once
                //   the whole entry is read (ApplyRecordDelimiter), because the ORGANIZATION clause may follow this one.
                // The clause's syntax rule (SR1, "may be specified only for variable-length records") needs the record
                // descriptions, so it runs post-build (ScreenRecordDelimiter). This arm is LAST because every preceding
                // clause has a distinct leading token and `recordKeyClause` already back-tracks past `RECORD DELIMITER`.
                else if (clauses.recordDelimiterClause() is { } rd)
                {
                    using var at = Edition.At(rd.cobolWord() ?? (Antlr4.Runtime.ParserRuleContext)rd);
                    file.RecordDelimiterAt = Edition.Cursor;
                    if (rd.STANDARD_1() is not null)
                    {
                        file.RecordDelimiter = "STANDARD-1";
                        Edition.Declined(DiagnosticCatalog.RecordDelimiterUnsupported,
                            $"the RECORD DELIMITER clause on file '{name}' ({DataBinder.Spelled(rd)})");
                    }
                    else
                    {
                        file.RecordDelimiter = CobolNames.UpperFold(rd.cobolWord().GetText());
                        if (!RecordDelimiterNames.IsName(file.RecordDelimiter))
                            Edition.Error(DiagnosticCatalog.RecordDelimiterNameUndefined,
                                $"file '{name}': RECORD DELIMITER IS {file.RecordDelimiter} names no method — the implementor-names "
                                + $"of the clause are {string.Join(" and ", RecordDelimiterNames.Names)} ("
                                + Edition.Edition.Cite("§1985:VII.2.8.4 GR3", "§2023:12.4.5.11.3 SR2", y2002: "§2002:12.3.4.11.2 SR2", y2014: "§2014:12.4.4.10.2 SR2")
                                + ")");
                    }
                }
            }
            ApplyRecordDelimiter(file, name);
            // §2023:12.4.5.5.2 SR2 — "The DYNAMIC and RANDOM phrases shall not be specified for a sequential file."
            // A FILE CONTROL ENTRY rule, so it belongs HERE, beside the clauses it relates, and not on any verb:
            // it constrains the ENTRY whether or not the file is ever read, written or started.
            // The general format says the same thing structurally — Format 3 (sequential) admits only
            // `[ ACCESS MODE IS SEQUENTIAL ]` — but a format is not a check, and nothing screened this.
            // ⛔ THE ORGANIZATION MAY BE UNWRITTEN. §2023:12.4.5.10.3 GR6: "When the ORGANIZATION clause is not
            // specified, sequential organization with the RECORD SEQUENTIAL phrase is implied" (§1985:VII.2.6.3 GR3: "When the
            // ORGANIZATION clause is not specified, sequential organization is implied"), so the bare
            // `SELECT F ASSIGN … ACCESS MODE IS RANDOM.` is under this rule too and is the shape a screen keyed
            // on a written clause would miss; `FileModel.Organization` already defaults to Sequential, so
            // `IsSequential` covers the omitted clause, RECORD SEQUENTIAL and LINE SEQUENTIAL in one predicate.
            // That LINE SEQUENTIAL is under "a sequential file" is DERIVED, not assumed: §2023:12.4.5.10.3 GR2/GR3
            // put both sequential phrases in the ORGANIZATION clause, that clause is written only in the
            // Format-3 file control entry, and §2023:12.4.5.2 SR11 says "Format 3 shall be specified only for a
            // sequential file or a report file".
            // Edition-invariant (all four): no `docs/VERSION_CHANGE_REFERENCE.md` row touches §2023:12.4.5.5, and the
            // 1985 sequential-I-O file control entry likewise offered no ACCESS MODE but SEQUENTIAL.
            // WHY THIS MATTERS DOWNSTREAM: without it, `IsSequential && AccessMode != Sequential` is a REACHABLE
            // state, and the verbs then read a file that has no keys through their keyed rules — §2023:14.9.30.3
            // SR8/SR9 imply no NEXT under RANDOM, so §2023:14.9.30.4 GR19 turns the READ into a Format-2 random read
            // on a keyless connector. Every statement-level screen that tests `AccessMode == Random` on a
            // SEQUENTIAL-organization file is defence-in-depth from here on, never the only guard.
            // The predicate NAMES THE TWO PHRASES the rule names, rather than negating SEQUENTIAL: the rule is
            // "DYNAMIC and RANDOM shall not be specified", not "only SEQUENTIAL may be", and a mode the standard
            // adds later would then be screened by a rule that does not mention it.
            if (file.IsSequential && file.AccessMode is FileAccessMode.Random or FileAccessMode.Dynamic)
            {
                using var acc2 = Edition.At(accessAt);   // the ACCESS MODE clause itself (null ⇒ the entry cursor)
                Edition.Error(DiagnosticCatalog.AccessModeNotSequentialOnSequentialFile,
                    $"file '{name}': ACCESS MODE IS {file.AccessMode.ToString().ToUpperInvariant()} may not be "
                    + $"specified for a sequential file — this entry's organization is "
                    + file.OrganizationFace(Edition.Edition)
                    + " (" + Edition.Edition.CiteRule(
                        "§1985:VII.2.4.2, whose ACCESS MODE clause for a sequential file prints SEQUENTIAL alone",
                        "§2023:12.4.5.5.2 SR2",
                        y2002: "§2002:12.3.4.4.2 SR2",
                        y2014: "§2014:12.4.4.4.2 SR2") + ")");
            }
            // §2023:12.4.5.2 SR12 — "If the LINE SEQUENTIAL phrase of the ORGANIZATION clause is specified, the RESERVE
            // clause shall not be specified". A clause-pair exclusion decidable from the entry alone,
            // so it sits here beside its two siblings and not in FileControlKeyRules (FILES_DESIGN D19).
            // ⛔ The predicate is LINE SEQUENTIAL itself, NOT `IsSequential`: RECORD SEQUENTIAL and the omitted
            // clause (§2023:12.4.5.10.3 GR6) are sequential too and keep RESERVE (NIST IX4014, SQ2034, SQ2264 …).
            // The ORGANIZATION clause may follow the RESERVE clause, so the screen waits for the whole entry.
            // Reachable at 2023 only: below it the phrase is refused by its introduction gate. The subject is the WRITTEN
            // phrase, so a file made line sequential by RECORD DELIMITER IS LINE-SEQUENTIAL keeps its RESERVE clause:
            // its connector allocates the areas as every sequential connector does.
            if (file.LineSequentialPhraseWritten && reserveAt is not null)
            {
                using var rsv2 = Edition.At(reserveAt);
                Edition.Error(DiagnosticCatalog.ReserveOnLineSequentialFile, $"file '{name}': the RESERVE clause "
                    + $"({WrittenSource.Of(reserveAt)}) may not be specified for a LINE SEQUENTIAL file (ISO §2023:12.4.5.2 SR12)");
            }
            // §2023:12.4.5.9.3 SR2: WITH LOCK ON MULTIPLE RECORDS shall not be specified for a sequentially-accessed
            // or sequential-organization file. The organization half is `FileModel.IsSequential` — the ONE
            // spelling of "this file has sequential organization" (§2023:12.4.5.10.3 GR2/GR3/GR6), shared with the
            // §2023:12.4.5.5.2 SR2 screen above and with every verb-side reroute, rather than a second open-coded
            // copy of the enum pair that a future organization would have to be added to twice.
            if (file.LockMode is { Multiple: true }
                && (file.AccessMode is FileAccessMode.Sequential || file.IsSequential))
                Edition.Error(DiagnosticCatalog.LockMultipleOnSequentialFile, $"file '{name}': LOCK MODE … WITH LOCK ON MULTIPLE RECORDS may "
                    + "not be specified for a sequential-access or sequential-organization file (ISO §2023:12.4.5.9.3 SR2)");
            // ⛔ §2023:14.9.27.3 SR8 IS **NOT** CHECKED HERE, AND MUST NEVER BE RE-ADDED. It is a syntax rule of the
            // OPEN STATEMENT about file-name-1, which §2023:14.9.27.2's general format defines as the OPEN
            // statement's operand: BOTH disjuncts of its antecedent presuppose an OPEN ("if the sharing phrase
            // is omitted from the OPEN statement and the ALL phrase is specified in the SHARING clause of the
            // file control entry for file-name-1 or if the ALL phrase is specified on the OPEN statement"), and
            // its leading conjunct ("When file-name-1 is not subject to an APPLY COMMIT clause") keys on the
            // I-O-CONTROL paragraph, which is bound LATER — so this site could not evaluate the antecedent even
            // if the rule reached it. The SHARING clause's own clause imposes nothing of the kind: §2023:12.4.5.15.3
            // has exactly ONE general rule ("The SHARING clause specifies the sharing mode to be used for the
            // file unless it is overridden by the SHARING phrase of the OPEN statement") and NO syntax rules, so
            // §2023:14.9.27.3 SR8 is the standard's only source of a LOCK MODE requirement anywhere.
            // A second copy here dropped the antecedent and rejected legal source — a file whose OPEN supplies
            // its own non-ALL sharing phrase, and a file never opened at all — while duplicating the diagnostic
            // for programs that DO violate it. THE ONE HOME IS StatementValidation.CheckOpenSharingAllOther,
            // called from SequentialIoBinder.BindOpen per file-name (
            // conformance:OpenSharingLockModeTests pins the single-diagnostic count).
            _host.Words.DeclareUserWord(name, UserWordKind.FileName);   // §2023:8.3.2.2 — the one declaration funnel
            _host.Symbols.Files.Declare(file, name, selected: screened);
        }
    }

    /// <summary>Apply the method the RECORD DELIMITER clause's implementor-name selects (<see cref="RecordDelimiterNames"/>;
    /// §1985:VII.2.8.4 GR3, §2023:12.4.5.11.4 GR4), once the whole entry is read. LINE-SEQUENTIAL makes a
    /// sequential file LINE SEQUENTIAL; BINARY-SEQUENTIAL is the record sequential method a sequential file already has,
    /// so it changes nothing, and on a file whose ORGANIZATION clause writes LINE SEQUENTIAL it names a method the file
    /// cannot have and is refused. A relative or indexed file is left alone: the clause is Format 3's alone, and
    /// §2023:12.4.5.2 SR11 refuses it there (<see cref="FileControlKeyRules"/>).</summary>
    private void ApplyRecordDelimiter(FileModel file, string name)
    {
        if (file.RecordDelimiter is not { } word || !RecordDelimiterNames.TryMethod(word, out var method) || !file.IsSequential)
            return;
        if (method is FileOrganization.LineSequential)
        {
            if (file.Organization is FileOrganization.Sequential)
            {
                file.Organization = FileOrganization.LineSequential;
                file.LineSequentialByDelimiter = true;
            }
        }
        else if (file.Organization is FileOrganization.LineSequential)
        {
            using var at = Edition.At(file.RecordDelimiterAt);
            Edition.Error(DiagnosticCatalog.RecordDelimiterNameUndefined,
                $"file '{name}': RECORD DELIMITER IS {word} names the record sequential method, the 4-byte length prefix, and the "
                + "file's ORGANIZATION clause writes LINE SEQUENTIAL, whose records end at the line delimiter (§2023:9.1.7.2); "
                + "a line sequential file takes RECORD DELIMITER IS LINE-SEQUENTIAL or no RECORD DELIMITER clause");
        }
    }

    /// <summary>§2023:12.4.5.11.3 SR1 and §1985:VII.2.8.3 SR1 — the RECORD DELIMITER clause "may be specified only for
    /// variable-length records". Post-build, because whether the records vary is the file description
    /// entry's to say (<see cref="FileModel.HasVariableLengthRecords"/>). Asked of BOTH arms: §2023:4.2.6 ¶3's licence not
    /// to diagnose syntax errors in unsupported syntax reaches the declined STANDARD-1 phrase, never the clause's
    /// placement. A sort-merge, relative or indexed file is skipped: the clause is refused there by its format
    /// (§2023:12.4.5.2 SR11 and SR13), and one refusal of one clause is enough.</summary>
    private void ScreenRecordDelimiter(FileModel file)
    {
        if (file.RecordDelimiter is not { } word || !file.HasFd || file.IsSortMerge || !file.IsSequential
            || file.HasVariableLengthRecords) return;
        string why = file.RecordContains is { } n
            ? $"its RECORD CONTAINS {n} CHARACTERS clause specifies fixed-length records ("
              + Edition.Edition.Cite("§1985:VII.3.8.4 GR3", "§2023:13.18.43.4 GR6", y2002: "§2002:13.16.41.3 GR6", y2014: "§2014:13.18.43.3 GR6") + ")"
            : "it writes no RECORD clause and no record description of it is variable-length, so this implementation gives "
              + "it fixed-length records ("
              + Edition.Edition.Cite("§1985:II.2.1.4.3", "§2023:13.18.43.4 GR5", y2002: "§2002:13.16.41.3 GR5", y2014: "§2014:13.18.43.3 GR5")
              + "; WiseOwl COBOL's conformance statement, section 7, Annex A.1 item 147)";
        using var at = Edition.At(file.RecordDelimiterAt);
        Edition.Error(DiagnosticCatalog.RecordDelimiterOnFixedLengthRecords,
            $"file '{file.DisplayName}': RECORD DELIMITER IS {word} is specified for fixed-length records — {why}; the clause "
            + "\"may be specified only for variable-length records\" ("
            + Edition.Edition.Cite("§1985:VII.2.8.3 SR1", "§2023:12.4.5.11.3 SR1", y2002: "§2002:12.3.4.11.2 SR1", y2014: "§2014:12.4.4.10.2 SR1")
            + "). A RECORD IS VARYING or a RECORD CONTAINS integer TO integer clause specifies variable-length records.");
    }

    /// <summary>Capture the SOURCE phrase of a RECORD KEY (ISO §2023:12.4.5.12.2) or ALTERNATE RECORD KEY (§2023:12.4.5.6.2)
    /// clause AS WRITTEN — record-key-name-1 and its data-name-2 operands in the order specified, each operand
    /// through the ONE file-clause capture (<see cref="DataBinder.ClauseDataName"/>, which refuses the shapes a data-name-n
    /// position does not admit) with the cursor its post-build rules report at. The key is resolved in
    /// <see cref="ResolveFiles"/>, as data-name-1's is: "Record-key-name-1 defines a record key consisting of the
    /// concatenation of all occurrences of data-name-2 in the order specified" (§2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4
    /// GR2; Annex A.3 item 40, provided — kb/Work PB1099 Q1, which retired the COBOL1954 refusal).
    /// <para>ONE capture for BOTH clauses: the two general formats print the SAME brace group, so a second copy
    /// would be the two-arm shape (feedback_two_arm_dispatch). record-key-name-1 is DECLARED here, through the one
    /// declaration funnel, because the phrase is what defines it (§2023:8.3.2.2.24).</para></summary>
    private RecordKeySource CaptureRecordKeySource(Core.RecordKeySourcePhraseContext src, string clause, SubscriptedClauseOperand row,
        string subscriptRule)
    {
        string keyName = src.recordKeyName().GetText();
        using (Edition.At(src.recordKeyName()))
            _host.Words.DeclareUserWord(keyName, UserWordKind.RecordKeyName);
        var operands = new List<KeySourceOperand>();
        foreach (var dref in src.dataReference())
        {
            var (operand, subscripts) = _host.ClauseDataNameSubscripted(dref, $"{clause} SOURCE", row, subscriptRule);
            using var _ = Edition.At(dref);
            operands.Add(new KeySourceOperand { Operand = operand, Subscripts = subscripts, At = Edition.Cursor });
        }
        return new RecordKeySource { Name = keyName, Operands = operands };
    }

    /// <summary>Capture one file-control COLLATING SEQUENCE clause as written (ISO §2023:12.4.5.7) — resolved to per-key
    /// weight tables post-build in <see cref="ResolveFileCollating"/> (the keys are not yet bound here). Format 2 is
    /// OF-led; Format 1 is the FOR-split or the IS alphabet-name-1 [alphabet-name-2] form.</summary>
    private void CaptureFileCollating(FileModel file, Core.FileCollatingSequenceClauseContext ctx)
    {
        using var _ = Edition.At(ctx);
        if (ctx.OF() is not null)   // Format 2 (key-level): OF {key}… IS alphabet-name-3
        {
            // Each key through the ONE data-name-n capture: qualified names are legal (§2023:8.4.2.2.1),
            // and SR6's "shall not be subscripted" is refused by name there.
            var keys = ctx.dataReference()
                .Select(d => _host.ClauseDataNameSubscripted(d, "COLLATING SEQUENCE OF", SubscriptedClauseOperand.KeyCollatingSequence, _host.OperandSubscriptRule("", "", "\"Data-name-1 and record-key-name-1 shall not be subscripted\" (ISO §2014:12.4.4.6.2 SR6)", "\"Data-name-1 and record-key-name-1 shall not be subscripted\" (ISO §2023:12.4.5.7.3 SR6)")))
                .Select(k => new CollatingKeyOperand { Operand = k.Name, Subscripts = k.Subscripts })
                .ToList();
            var clause = new KeyLevelCollatingClause(keys, ctx.cobolWord(0).GetText(), Edition.Cursor);
            file.KeyLevelCollating.Add(clause);
            _keyLevelAlphabets[clause] = _host.SpecialNames.WrittenAlphabet(ctx.cobolWord(0));
            _host.SpecialNames.UseAlphabetName(ctx.cobolWord(0));   // the clause's §2023:8.3.2.2 use
            return;
        }
        if (file.FileLevelCollatingCount++ == 0) file.FileLevelCollatingAt = Edition.Cursor;   // §2023:12.4.5.7.3 SR3 — at most one file-level clause
        var (alnumWord, natWord) = ChoiceIndicators.AlphabetPair(Edition, ctx.collatingForPhrase(),
            f => f.NATIONAL() is not null, f => f.cobolWord(), ctx.cobolWord(),
            $"file '{file.DisplayName}' COLLATING SEQUENCE", new("12.4.5.7.2 Format 1", "12.4.4.6.1 Format 1", "12.3.4.6.1 Format 1"), ConstructRegistry.Row(Constructs.FileCollatingClause2002));
        file.FileLevelCollating = (alnumWord?.GetText(), natWord?.GetText());
        // Each written name is read where it stands (SpecialNamesBinder.WrittenAlphabet); SR1/SR2 screen them post-build.
        _fileLevelAlphabets[file] = (alnumWord is null ? null : _host.SpecialNames.WrittenAlphabet(alnumWord),
            natWord is null ? null : _host.SpecialNames.WrittenAlphabet(natWord));
        // The written names are this clause's §2023:8.3.2.2 uses.
        foreach (var word in new[] { alnumWord, natWord }.OfType<Antlr4.Runtime.ParserRuleContext>()) _host.SpecialNames.UseAlphabetName(word);
    }

    /// <summary>Resolve each INDEXED key's collating-weight table from the file's §2023:12.4.5.7 COLLATING SEQUENCE
    /// clauses (post-build — the keys are bound by now). Per §2023:12.4.5.7.4 the sequence for a key is, in order: (GR6)
    /// a Format-2 clause naming it; else (GR2/GR3) the Format-1 default for the key's CLASS; else (GR4/GR5) the
    /// native sequence of that class (null weights = ordinal) — see <see cref="ResolveKeyCollating"/>. The clause's
    /// syntax rules are screened HERE, as written and before any key is resolved: SR3 (one file-level clause),
    /// SR1/SR2 (the Format-1 alphabets' classes), SR4/SR5 (Format-2 names are declared keys), SR7 (alphabet-name-3
    /// against each named key's class) and SR8 (a key in at most one clause).
    /// <para>⛔ SR1/SR2 ARE RULES ABOUT THE CLAUSE, NOT ABOUT THE KEYS IT REACHES. They are NOT
    /// checked lazily, inside the per-key resolution: an alphabet-name-1 that every key's Format-2 clause
    /// shadowed would never be looked at (`COLLATING SEQUENCE IS NOSUCH` would compile clean) and alphabet-name-2 would never be
    /// read at all.</para></summary>
    private void ResolveFileCollating(FileModel file)
    {
        using var fileLevelAt = Edition.At(file.ClauseOrEntryAt(file.FileLevelCollatingAt));   // the file-level clause
        if (file.FileLevelCollatingCount > 1)
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': at most one file-level "
                + "COLLATING SEQUENCE clause may be specified in one file control entry (ISO §2023:12.4.5.7.3 SR3)");
        if (file.FileLevelCollating is null && file.KeyLevelCollating.Count == 0) return;   // no clause → native

        // ⛔ THIS IS §2023:12.4.5.2 SR8's FIRST SENTENCE over the collating-sequence-clause operand, not §2023:12.4.5.7.1.
        // The clause appears ONLY in §2023:12.4.5.1's Format 1 (indexed), so writing it specifies Format 1, and SR8 —
        // "Format 1 shall be specified only for an indexed file" — is the sentence that forbids it elsewhere.
        // §2023:12.4.5.7.1 is the clause's GENERAL paragraph ("…for an indexed file"), which is descriptive prose and
        // states no obligation, so it is not cited as a rule. The rule's other operands — the RECORD KEY, ALTERNATE RECORD KEY and RELATIVE KEY clauses —
        // are rows of FileControlKeyRules; this one stays here because the test is also the GUARD that stops the
        // rest of this method (there are no keys on a non-indexed file to resolve alphabets for), and splitting
        // a guard from its report would leave the resolution running on an entry it has already refused.
        if (file.Organization != FileOrganization.Indexed)
        {
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': a file-control COLLATING "
                + "SEQUENCE clause is a Format-1 clause and shall be specified only for an indexed file — this "
                + $"file is {file.OrganizationFace(Edition.Edition)} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.2 SR9", "§2023:12.4.5.2 SR8", y2014: "§2014:12.4.4.2 SR8") + $")");
            return;
        }

        // SR4/SR5: every Format-2 operand shall name a declared RECORD KEY or ALTERNATE RECORD KEY of this file — SR4
        // a data-name-1 key, SR5 a SOURCE-form key by its record-key-name. A data-name operand is a qualified
        // data-name, so it is RESOLVED — §2023:8.4.2.2 over the file's key items — and compared by ITEM:
        // two files' keys may share a name, and only qualification tells them apart.
        var fileKeys = new List<RecordKey>();
        if (file.PrimeKey is { } pk) fileKeys.Add(pk);
        fileKeys.AddRange(file.AlternateKeys.Select(a => a.Key));
        // SR8: "Neither data-name-1 nor record-key-name-1 shall be specified in more than one COLLATING SEQUENCE
        // clause." The boundary is the CLAUSE, and the screen is per OPERAND *within* it: §2023:12.4.5.7.2's Format-2
        // figure is `OF { data-name-1 | record-key-name-1 } … IS alphabet-name-3`, and by §2023:5.2.7 the ellipsis
        // applies to the brace group, so ONE clause may list the same key twice — and one clause is never "more
        // than one". Hence the shared ConstructOperandRegister (the clause is the construct), never a HashSet
        // hoisted out of the clause loop: that screened per operand across ALL clauses at once and rejected
        // `COLLATING SEQUENCE OF IX-KEY IX-KEY IS ALPHA-X` with a diagnostic the program itself falsified
        // (the same shape holds on §2023:14.9.49.3's USE rules, through the same register).
        // GR6 is unaffected by the repeat: ResolveKeyCollating takes the FIRST clause naming the key, and a key
        // listed twice in one clause is named by that one clause, so it resolves to that clause's alphabet-name-3.
        var namedIn = new ConstructOperandRegister<RecordKey>(ReferenceEqualityComparer.Instance);
        foreach (var clause in file.KeyLevelCollating)
        {
            var (keys, _, at) = clause;
            var alphabet3 = _keyLevelAlphabets[clause];
            using var _ = Edition.At(at);
            foreach (var k in keys)
            {
                string written = k.Operand.Written;
                if (_host.State.Clauses.RefusedClauseOperands.Contains(k.Operand.Name)) continue;   // SR6 / shape — refused at capture
                k.Key = CollatingKeyNamed(file, k, fileKeys, written);
                if (k.Key is null) continue;
                if (namedIn.Register(k.Key) is ConstructOperand.Duplicate)   // an EARLIER clause named it
                    Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': key '{written}' is "
                        + "named in more than one COLLATING SEQUENCE clause (ISO §2023:12.4.5.7.3 SR8)");
            }
            namedIn.EndConstruct();   // the clause is complete — a repeat from here on is across clauses
            // SR7 — alphabet-name-3 against the class of EACH key the clause names: "When the class of data-name-1
            // or record-key-name-1 is national, alphabet-name-3 shall reference an alphabet that defines a national
            // collating sequence; otherwise, alphabet-name-3 shall reference an alphabet that defines an
            // alphanumeric collating sequence." An undeclared alphabet breaks both halves and is said once.
            if (!alphabet3.IsAlphabetName)
            {
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"OF {string.Join(' ', keys.Select(k => k.Operand.Written))} IS '{alphabet3.Name}' — alphabet-name-3 names no alphabet declared in SPECIAL-NAMES "
                    + "(ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR6", "§2023:12.4.5.7.3 SR7", y2014: "§2014:12.4.4.6.2 SR7") + ")");
                continue;
            }
            foreach (var k in keys.Where(k => k.Key is not null).DistinctBy(k => k.Key!, ReferenceEqualityComparer.Instance))
                if (k.Key is { } key && ItemCategory.IsAlphanumericOrNational(key.CategorySource, Edition.Edition)
                    && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, alphabet3, IsNationalKey(key)) is { } fault)
                    Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING "
                        + $"SEQUENCE OF '{k.Operand.Written}' IS '{alphabet3.Name}' — "
                        + $"'{k.Operand.Written}' is of class "
                        + $"{(IsNationalKey(key) ? "national" : "alphanumeric")}, so alphabet-name-3 shall reference an "
                        + $"alphabet that defines {(IsNationalKey(key) ? "a national" : "an alphanumeric")} collating "
                        + $"sequence; {fault} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR6", "§2023:12.4.5.7.3 SR7", y2014: "§2014:12.4.4.6.2 SR7") + $")");
        }

        // SR1/SR2 — the Format-1 alphabet names, screened as WRITTEN, whatever keys they end up reaching.
        if (_fileLevelAlphabets.TryGetValue(file, out var fileLevel) && fileLevel is var (alnum, nat))
        {
            using var _ = Edition.At(file.FileLevelCollatingAt);
            if (alnum is not null && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, alnum, national: false) is { } f1)
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"'{alnum.Name}' — alphabet-name-1 shall reference an alphabet that defines an alphanumeric collating "
                    + $"sequence; {f1} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR1", "§2023:12.4.5.7.3 SR1", y2014: "§2014:12.4.4.6.2 SR1") + $")");
            if (nat is not null && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, nat, national: true) is { } f2)
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"'{nat.Name}' — alphabet-name-2 shall reference an alphabet that defines a national collating "
                    + $"sequence; {f2} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR2", "§2023:12.4.5.7.3 SR2", y2014: "§2014:12.4.4.6.2 SR2") + $")");
        }

        file.PrimeKeyCollation = ResolveKeyCollating(file, file.PrimeKey);
        foreach (var alt in file.AlternateKeys)
            file.AlternateKeyCollations.Add(ResolveKeyCollating(file, alt.Key));
    }

    /// <summary>A record key's CLASS for §2023:12.4.5.7 — national when the key is category national (a PIC N item or a
    /// GROUP-USAGE NATIONAL group), alphanumeric otherwise. Only keys §2023:12.4.5.12.3 SR2 / §2023:12.4.5.6.3 SR2 admit
    /// (alphanumeric or national) reach a caller.</summary>
    private bool IsNationalKey(RecordKey key) => !ItemCategory.IsAlphanumeric(key.CategorySource, Edition.Edition);

    /// <summary>The RECORD KEY or ALTERNATE RECORD KEY one key-level COLLATING SEQUENCE operand names — ISO
    /// §2023:12.4.5.7.3 SR4: "shall be a name specified as the data-name in an ALTERNATE RECORD KEY clause or in a
    /// RECORD KEY clause in the file control entry", SR5: "Record-key-name-1 shall be a name specified as a
    /// record-key-name in an ALTERNATE RECORD KEY clause or in a RECORD KEY clause in the file control entry" — or
    /// null, REPORTED, when it names none (kb/Work PB1099).
    /// <para>⛔ BOTH READINGS IN ONE COUNTED SET (kb/Work PB1099). The operand position admits
    /// data-name-1 or record-key-name-1, and §2023:8.3.2.2 lets one word be both, so the record-key-names this entry
    /// declares (<see cref="FileNames.RecordKeyNamesOf"/>, which reads §2023:8.4.2.2.2 Format 6's file-name
    /// qualifier) and the qualified data-names resolved by §2023:8.4.2.2 and narrowed to this file's data-name-1 key
    /// items are ONE candidate set: qualification is what separates two files' same-named keys (the case that used
    /// to be a parse error), and a reference that still leaves two readings is ambiguous (§2023:8.4.2.2.3 SR1) — never
    /// "the record-key-name first". A key clause whose own operand failed to resolve has already been reported, so
    /// an operand naming it is not reported a second time as "not a key"
    /// (<see cref="FileNames.DeclaresUnresolvedKeyNamed"/>: one fault, one verdict).</para></summary>
    private RecordKey? CollatingKeyNamed(FileModel file, CollatingKeyOperand k, IReadOnlyList<RecordKey> keys,
                                         string written)
    {
        var readings = _host.Symbols.Files.RecordKeyNamesOf(file, k.Operand)
            .Plus(_host.Symbols.IdentifyDataName(k.Operand, Model.Scope.Program)
                .Where(i => keys.Any(key => key.Names(i, k.Subscripts)))
                .Select(KeyNameReading (i) => new KeyNameReading.DataName(i)));
        if (readings.Count > 0)
            return _host.UniqueOrReportAmbiguous(readings, $"file '{file.DisplayName}': COLLATING SEQUENCE OF", written, out _) switch
            {
                KeyNameReading.RecordKeyName rk => file.KeyAt(rk.KeyIndex),
                KeyNameReading.DataName dn => keys.Single(key => key.Names(dn.Item, k.Subscripts)),
                _ => null,
            };
        if (!_host.Symbols.Files.DeclaresUnresolvedKeyNamed(file, k.Operand))
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': COLLATING SEQUENCE OF "
                + $"'{written}' — '{written}' is not a RECORD KEY or ALTERNATE RECORD KEY of this file "
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:12.3.4.6.2 SR4/SR5", "§2023:12.4.5.7.3 SR4/SR5", y2014: "§2014:12.4.4.6.2 SR4/SR5")})");
        return null;
    }

    /// <summary>Resolve one key's collating sequence BY THE KEY'S CLASS (§2023:12.4.5.7.4): a Format-2 alphabet naming
    /// the key wins (GR6); else the Format-1 alphabet of the key's class — alphabet-name-1 for a key of class
    /// alphanumeric (GR2), alphabet-name-2 for a key of class national (GR3); else that class's native sequence
    /// (GR4/GR5 — null, ordinal). An alphabet whose class the screen above refused resolves to native (the compile
    /// has already failed).
    /// <para>⛔ THE ALPHABET IS PICKED BY KEY CLASS: a key that took <c>keyLevel ?? FileLevelCollating.Alnum</c> regardless would let an
    /// alphanumeric alphabet re-order — and re-judge the uniqueness of — a NATIONAL key (a spurious '22' on a
    /// legal WRITE), and <c>FOR NATIONAL IS alphabet-name-2</c> would be stored and never read, silently.</para>
    /// <para>An ALPHANUMERIC alphabet resolves to its <see cref="AlphabetDef"/> — a literal-phrase table or, per
    /// owner decision Q3 (determination L8), a LOCALE sequence. A NATIONAL alphabet that is the native national
    /// sequence (NATIVE, UCS-4 — <see cref="AlphabetDef.IsIdentity"/>) resolves to native, which is exactly
    /// GR3. One defined by literals or LOCALE is Annex A.3 item 41's processor-dependent capability, which this
    /// implementation does not provide: it is DECLINED by name (COBOL1584), and refused rather than accepted
    /// inert because an inert compile would order the key — and judge its uniqueness — by a different sequence
    /// than the one written (docs/CONFORMANCE.md §2 rows 41–42).</para></summary>
    private AlphabetDef? ResolveKeyCollating(FileModel file, RecordKey? key)
    {
        if (key is null || !ItemCategory.IsAlphanumericOrNational(key.CategorySource, Edition.Edition)) return null;   // SR2 has refused it
        bool national = IsNationalKey(key);
        CollatingAlphabet? alphabet = null;
        var where = file.FileLevelCollatingAt;
        // GR6 — the FIRST key-level clause naming this key ITEM (operands resolved in ResolveFileCollating, never compared by spelling: a qualified operand would not name its key).
        foreach (var clause in file.KeyLevelCollating)
            if (clause.Keys.Any(k => ReferenceEquals(k.Key, key))) { alphabet = _keyLevelAlphabets[clause]; where = clause.At; break; }
        if (alphabet is null && _fileLevelAlphabets.TryGetValue(file, out var fileLevel))
            alphabet = national ? fileLevel.Nat : fileLevel.Alnum;   // GR3 / GR2
        if (alphabet is null) return null;                                                       // GR5 / GR4

        if (!national)
            return alphabet.Alphanumeric?.NonIdentity;   // used at capture
        using var _ = Edition.At(where);
        if (alphabet.National is { HasCollatingSequence: true, IsIdentity: false } nd)
            Edition.Declined(DiagnosticCatalog.FileCollatingNationalUnsupported, $"file '{file.DisplayName}': national "
                + $"record key '{key.Face}' under COLLATING SEQUENCE '{alphabet.Name}' ({nd.Phrase})");
        return null;
    }

    /// <summary>Map the <c>sharingMode</c> production to the model enum. ONE mapper for BOTH of its writers —
    /// the file control entry's SHARING clause (ISO §2023:12.4.5.15) and the OPEN statement's sharing phrase
    /// (§2023:14.9.27.2), which are the same grammar production and therefore the same three words. ONE copy serves both: a
    /// second one in <c>SequentialIoBinder</c> would force a fourth mode word to be added in two places.</summary>
    internal static SharingMode MapSharing(Core.SharingModeContext m) =>
        m.READ() is not null ? SharingMode.ReadOnly
        : m.NO() is not null ? SharingMode.NoOther
        : SharingMode.AllOther;   // ALL OTHER

    /// <summary>Map the LOCK MODE clause (ISO §2023:12.4.5.9): MANUAL / AUTOMATIC + single/MULTIPLE granularity.</summary>
    private static LockModeInfo MapLockMode(Core.LockModeClauseContext lm) =>
        new(lm.AUTOMATIC() is not null ? LockKind.Automatic : LockKind.Manual,
            lm.lockOnPhrase()?.multipleKeyword() is not null);

    /// <summary>The ORGANIZATION clause (ISO §2023:12.4.5.10.3 GR2–GR5) → the bound organization. The clause is
    /// optional and so is the absent-clause case: §2023:12.4.5.10.3 GR6 — "When the ORGANIZATION clause is not
    /// specified, sequential organization with the RECORD SEQUENTIAL phrase is implied" — is the null arm.
    /// <para>THE ONE RECOGNITION SITE for line sequential, which is a COBOL-2023 introduction;
    /// its edition gate is <c>VersionConformancePass.ParseArm.VisitOrganizationClause</c>, never here — this
    /// binder is edition-agnostic.</para></summary>
    private static FileOrganization MapOrganization(Core.OrganizationClauseContext org)
    {
        var t = org.organizationType();
        if (t is null) return FileOrganization.Sequential;
        if (t.LINE() is not null) return FileOrganization.LineSequential;
        if (t.RELATIVE() is not null) return FileOrganization.Relative;
        if (t.INDEXED() is not null) return FileOrganization.Indexed;
        // `RECORD? SEQUENTIAL` — with or without the optional word RECORD (§2023:12.4.5.10.3 GR3), record sequential.
        return FileOrganization.Sequential;
    }

    private static FileAccessMode MapAccessMode(Core.AccessModeClauseContext acc)
    {
        var m = acc.accessMode();
        if (m?.RANDOM() is not null) return FileAccessMode.Random;
        if (m?.DYNAMIC() is not null) return FileAccessMode.Dynamic;
        return FileAccessMode.Sequential;
    }
}
