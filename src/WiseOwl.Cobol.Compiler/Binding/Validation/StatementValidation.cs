// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Frontend.Common;
using System.Diagnostics.CodeAnalysis;
using Antlr4.Runtime.Tree;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Validation;

using Core = CobolParserCore;
using DialectBehavior = WiseOwl.Cobol.Runtime.DialectBehavior;
using DialectBehaviors = WiseOwl.Cobol.Runtime.DialectBehaviors;

/// <summary>⭐ ONE ROW PER OPEN TAPE PHRASE — the two alternatives of ISO §2023:14.9.27.2's per-file-name
/// <c>[ REVERSED | WITH NO REWIND ]</c> bracket, each stating its own ORGANIZATION rule and its own OPEN MODE
/// rule AS DATA, so <see cref="StatementValidation.CheckOpenTapePhrase"/> is a lookup rather than a chain of
/// per-phrase methods. The two phrases' rules differ on BOTH axes — NO REWIND admits either sequential kind
/// (§2023:9.1.7.2) and INPUT or OUTPUT (§2023:14.9.27.3 SR5/SR6), REVERSED admits record sequential only and INPUT only
/// — which is exactly why a shared screen has to carry the difference as a row. A third tape phrase is a row
/// here and no edit anywhere else.</summary>
/// <param name="Phrase">The phrase AS WRITTEN, for the message.</param>
/// <param name="AdmitsOrganization">The rule's own organization predicate over the file control entry.</param>
/// <param name="OrganizationFace">How the admitted organization is named in the message.</param>
/// <param name="OrganizationClause">The rule that states the organization rule, in each edition's own number:
/// the 1985 clause is what a program compiled at <c>--std 85</c> reads, <see cref="EditionCite.Iso2002"/> and
/// <see cref="EditionCite.Iso2014"/> the editions' own.</param>
/// <param name="Modes">The open modes the phrase's group may specify.</param>
/// <param name="OpenModeClause">The rule that states the open-mode rule, in each edition's own number.</param>
/// <param name="OrganizationCode">The diagnostic for the organization rule.</param>
/// <param name="OpenModeCode">The diagnostic for the open-mode rule.</param>
internal readonly record struct OpenTapePhraseRule(
    string Phrase, Func<FileModel, bool> AdmitsOrganization, string OrganizationFace, EditionCite OrganizationClause,
    BoundOpenMode[] Modes, EditionCite OpenModeClause, string OrganizationCode, string OpenModeCode)
{
    /// <summary>The organization rule's citation text in the edition in force.</summary>
    public string OrganizationClauseIn(EditionInfo edition) => OrganizationClause.AtEveryOrganization(edition.Year);

    /// <summary>The open-mode rule's citation text in the edition in force.</summary>
    public string OpenModeClauseIn(EditionInfo edition) => OpenModeClause.AtEveryOrganization(edition.Year);

    /// <summary>§2023:14.9.27.3 SR5 + SR6 (§2002:14.8.26.2 SR4 + SR5, §2014:14.9.26.2 SR4 + SR5) — NO REWIND is for sequential
    /// files (§2023:9.1.7.2 admits BOTH sequential kinds, the same <see cref="FileModel.IsSequential"/> predicate the CLOSE twin
    /// §2023:14.9.6.3 SR1 tests) under INPUT or OUTPUT.</summary>
    private static readonly OpenTapePhraseRule NoRewind = new(
        "WITH NO REWIND", f => f.IsSequential, "sequential",
        new EditionCite("ISO §2023:14.9.27.3 SR5",
            Sequential1985: "§1985:VII.4.3.2 — the Sequential I-O module's OPEN general format is the one that prints WITH NO REWIND",
            Iso2002: "ISO §2002:14.8.26.2 SR4", Iso2014: "ISO §2014:14.9.26.2 SR4"),
        [BoundOpenMode.Input, BoundOpenMode.Output],
        new EditionCite("ISO §2023:14.9.27.3 SR6",
            Sequential1985: "§1985:VII.4.3.2 — WITH NO REWIND is written in the INPUT and OUTPUT groups only",
            Iso2002: "ISO §2002:14.8.26.2 SR5", Iso2014: "ISO §2014:14.9.26.2 SR5"),
        DiagnosticCatalog.OpenNoRewindOrganization.Code, DiagnosticCatalog.OpenNoRewindOpenMode.Code);

    /// <summary>COBOL-85's REVERSED — NARROWER than its sibling on BOTH axes (VERSION_CHANGE_REFERENCE row
    /// 7.12): RECORD sequential organization only, because the phrase's whole effect is the backward retrieval
    /// §2023:14.9.30.4 GR21c defines over a record number and §2023:14.9.30.3 SR7 denies to LINE SEQUENTIAL; and the
    /// INPUT group only, because the other three modes have no READ for a retrieval direction to govern. A file made line
    /// sequential by its RECORD DELIMITER IS LINE-SEQUENTIAL clause (<see cref="FileModel.LineSequentialByDelimiter"/>) is
    /// admitted: the phrase is COBOL-85's alone, and at COBOL-85 the implementor-name chooses only "the method used for
    /// determining the length of a variable length record" (§1985:VII.2.8.4 GR3), which "will not be reflected in the record
    /// area or the record size" (GR1), so the file is a sequential file, which §1985:VII.4.3.3 SR1 admits; whether its medium can
    /// deliver the records in reversed order is the run time's question (§1985:VII.4.3.4 GR10). Only --std 85 reaches this row
    /// (COBOL2210 and COBOL2211 refuse the phrase's source from COBOL-2002 on, which removed it, §2002:F.1 item 1), so the later
    /// editions' arms name that removal.</summary>
    private static readonly OpenTapePhraseRule Reversed = new(
        "REVERSED", f => f.Organization is FileOrganization.Sequential || f.LineSequentialByDelimiter, "record sequential",
        new EditionCite(
            "ISO §2023:14.9.30.4 GR21c — REVERSED establishes the backward retrieval only a record sequential "
            + "file's record number supports (§2023:14.9.30.3 SR7 denies it to LINE SEQUENTIAL)",
            Sequential1985: "§1985:VII.4.3.3 SR1", Iso2002: RemovedFrom2002),
        [BoundOpenMode.Input],
        new EditionCite(
            "COBOL-85's OPEN general format writes REVERSED in the INPUT group only",
            Sequential1985: "§1985:VII.4.3.2 — REVERSED is written in the INPUT group only", Iso2002: RemovedFrom2002),
        DiagnosticCatalog.OpenReversedOrganization.Code, DiagnosticCatalog.OpenReversedOpenMode.Code);

    private const string RemovedFrom2002 = "ISO §2002:F.1 item 1 — the REVERSED phrase of the OPEN statement is removed";

    /// <summary>⛔ THE ONE LOOKUP, and the reason the rows are named rather than indexed: a switch over the
    /// enum cannot silently mis-key when a member is inserted, and a member with NO row is LOUD at the first
    /// OPEN that writes the phrase instead of reading whichever row happened to sit at its ordinal. That is the
    /// drift guard this structure carries INSTEAD of a test asserting an array's order (CLAUDE.md rule 5 — the
    /// shape that makes the next case automatic).</summary>
    public static OpenTapePhraseRule For(BoundOpenTapePhrase phrase) => phrase switch
    {
        BoundOpenTapePhrase.NoRewind => NoRewind,
        BoundOpenTapePhrase.Reversed => Reversed,
        _ => throw new InvalidOperationException(
            $"no syntax-rule row for the OPEN tape phrase {phrase} — a new alternative of §2023:14.9.27.2's "
            + "per-file-name bracket needs its organization rule and its open-mode rule here (kb/Work PB668)"),
    };
}

/// <summary>
/// ⭐ ONE ROW PER CORRESPONDING VERB — the operand rule §2023:14.9.25.3 SR12, §2023:14.9.2.3 SR6 and §2023:14.9.44.3 SR6 each
/// state, AS DATA, so <see cref="StatementValidation.CheckCorrespondingGroupOperand"/> can ask each caller's own
/// rule instead of the intersection of the three.
/// <para>The three rules differ on two axes and agreed on neither before this: ADD and SUBTRACT enumerate FOUR
/// group kinds and exclude level-66 by name; MOVE says only "group data items" and never mentions level-66. A
/// shared screen therefore has to carry the difference as a row, not as a comment — a fourth CORRESPONDING verb
/// would be a row here and no edit anywhere else.</para>
/// </summary>
/// <param name="Verb">MOVE | ADD | SUBTRACT — the statement the programmer wrote, for the message.</param>
/// <param name="Clause">The caller's own rule, e.g. "§2023:14.9.2.3 SR6".</param>
/// <param name="Clause1985">The 1985 rule of the same effect.</param>
/// <param name="Clause2002">The 2002 rule of the same effect.</param>
/// <param name="Clause2014">The 2014 rule of the same effect.</param>
/// <param name="Admitted">The group kinds the rule's own text admits.</param>
/// <param name="ExcludesLevel66">True when the rule's text names level-number 66 (the arithmetic spellings), so
/// the diagnostic may quote it. MOVE's SR12 does not, and quoting it there was a miscitation.</param>
internal readonly record struct CorrespondingOperandRule(
    string Verb, string Clause, string Clause1985, string Clause2002, string Clause2014, GroupKinds Admitted, bool ExcludesLevel66)
{
    /// <summary>The syntax rule of the edition in force that makes the CORRESPONDING operands group items, without the "ISO " lead-in:
    /// §1985:VI.6.19.3 SR3 (MOVE), §1985:VI.6.6.3 SR1 (ADD) and §1985:VI.6.26.3 SR1 (SUBTRACT) at COBOL-85 (kb/Work PB4950), and
    /// each edition's own number from COBOL-2002 on (<see cref="Clause2002"/>, <see cref="Clause2014"/>).</summary>
    public string ClauseAt(EditionInfo edition) => edition.Cite(Clause1985, Clause, Clause2002, Clause2014);

    /// <summary>ISO §2023:14.9.25.3 SR12 — "Identifier-3 and identifier-4 shall specify group data items and shall
    /// not be reference-modified." Every group kind is a group data item, and NOTE 5 under §2023:14.9.25.4 GR11 puts
    /// it beyond doubt for the two the other verbs exclude: "For purposes of MOVE CORRESPONDING, bit group items
    /// and national group items are processed as group items, rather than as elementary items."</summary>
    public static readonly CorrespondingOperandRule Move =
        new("MOVE", "§2023:14.9.25.3 SR12", "§1985:VI.6.19.3 SR3", "§2002:14.8.24.2 SR10", "§2014:14.9.24.2 SR12", GroupKinds.Any,
            ExcludesLevel66: false);

    /// <summary>ISO §2023:14.9.2.3 SR6 — "Identifier-4 and identifier-5 shall be alphanumeric group items, national
    /// group items, variable-length groups, or strongly-typed group items and shall not be described with
    /// level-number 66."</summary>
    public static readonly CorrespondingOperandRule Add =
        new("ADD", "§2023:14.9.2.3 SR6", "§1985:VI.6.6.3 SR1", "§2002:14.8.2.2 SR6", "§2014:14.9.2.2 SR6", ArithmeticKinds, true);

    /// <summary>ISO §2023:14.9.44.3 SR6 — word for word ADD's SR6, with identifier-4 the subtrahend group.</summary>
    public static readonly CorrespondingOperandRule Subtract =
        new("SUBTRACT", "§2023:14.9.44.3 SR6", "§1985:VI.6.26.3 SR1", "§2002:14.8.40.2 SR6", "§2014:14.9.40.2 SR6", ArithmeticKinds, true);

    /// <summary>SR6's four admitted kinds, written ONCE because the two rules are the same sentence: a bit group
    /// is the one kind left out, and §2023:14.7.6 GR3 is why — "In an ADD or SUBTRACT statement, both of the data
    /// items are numeric data items", which no child of a bit group (category boolean, §2023:13.18.29.4 GR1) can be,
    /// so every implied pair would silently fail to correspond.</summary>
    private const GroupKinds ArithmeticKinds =
        GroupKinds.Alphanumeric | GroupKinds.National | GroupKinds.VariableLength | GroupKinds.StronglyTyped;
}

/// <summary>Which of an arithmetic statement's items the COBOL-85 composite of operands superimposes
/// (§1985:VI.6.4.4 SR2: "the superimposition of specified operands in a statement"; each statement names its
/// own). ADD and SUBTRACT use every operand (§1985:VI.6.6.3 SR3 a, §1985:VI.6.26.3 SR3 a; format 2 less the items
/// after GIVING, which the caller leaves out of the receivers), MULTIPLY and DIVIDE the RECEIVING items only
/// (§1985:VI.6.20.3 SR3; DIVIDE except the REMAINDER item, §1985:VI.6.11.3 SR3). From COBOL-2002 on the compiler counts
/// every operand whatever this says (the 2023 text: §2023:14.9.26.3 SR4, "determined by using all of the operands").</summary>
internal enum CompositeMembers
{
    /// <summary>Every operand and every receiver of the statement.</summary>
    AllOperands,

    /// <summary>The receiving data items alone at COBOL-85.</summary>
    ReceivingItems85,
}

/// <summary>
/// The edition-INVARIANT syntax-rule check catalog lifted out of the verb binders (P7 Step 10; the phase
/// doc's §Step 10). The contract (fixed at 10c, the AS-BUILT PLAN's convention): every <c>Check*</c> is a
/// PURE check — it reports to the ONE sink (<c>data.Edition</c>) with byte-identical message text and
/// returns the verdict (<c>true</c> = conformant); the CALLING verb binder owns all control flow (error
/// placeholders, statement aborts, operand rewrites). Edition GATING never lives here — the
/// <c>VersionConformancePass</c> is the sole edition funnel (DESIGN-version-conformance-pipeline); the
/// residual inline gates move VERBATIM with their verb binders until Exec Step E folds them.
/// </summary>
internal sealed class StatementValidation(DataBinder data)
{
    // ── THE STATEMENT-OPERAND SCREENS (COMPILE-TIME DIAGNOSTICS) ─────────────────────────
    //    A feature DEFERRAL, an ill-formed OPERAND and an illegal PLACEMENT are three different jobs. The two
    //    user-error jobs belong at COMPILE time, per ISO §2023:4.2.2 ¶2 ("An
    //    implementation shall provide a warning mechanism that optionally may be invoked by the user at compile
    //    time to indicate violations of the general formats and the explicit syntax rules of standard COBOL"),
    //    and they belong HERE, in the one syntax-rule check catalog, not at each verb binder.

    /// <summary>⛔ THE ONE file-name → <see cref="FileModel"/> resolution for a STATEMENT operand: UNLOCK, OPEN, CLOSE, READ,
    /// DELETE, DELETE FILE and START all resolve through <c>SymbolTable.Identify</c> here, so a word naming no
    /// file connector is reported at every edition and never compiles clean. Each of those statements' general formats writes the operand as
    /// <c>file-name-1</c>, and ISO §2023:8.4.2.1 fixes what a name must do: "In order to use a resource, a statement
    /// shall contain a reference that uniquely identifies that resource." A word that identifies no file
    /// connector identifies no resource.
    /// <para>The diagnostic is the EXISTING <see cref="DiagnosticCatalog.UndefinedReference"/> (COBOL1639),
    /// not a new code: "this source element defines no such name" is ONE rule, and the file-name space was
    /// simply missing from the place that already reports it for data-names (feedback_one_rule_one_place). A
    /// new statement that names a file gets the diagnostic by calling this, not by remembering to write
    /// one.</para></summary>
    /// <param name="name">The file-name as written.</param>
    /// <param name="verb">The statement, for the message, e.g. "OPEN".</param>
    /// <param name="file">The resolved model when this returns true.</param>
    /// <param name="admitsReportFile">True ONLY for the statements §2023:13.4.5.3 SR9 lists — CLOSE, and OPEN (whose
    /// INPUT / I-O half is <see cref="CheckOpenModeForFile"/>'s). Every other statement resolving a file-name is
    /// refused a report file by <see cref="ScreenReportFileReference"/>, so a new statement is screened by
    /// construction.</param>
    /// <param name="statementRule">The statement's own restatement of the report-file rule (empty where the edition's standard
    /// states none beside §1985:XIII.3.3.3 SR3), quoted with its
    /// citation, when it has one (SORT §2023:14.9.40.3 SR8, MERGE §2023:14.9.24.3 SR9).</param>
    /// <returns>true when the name identifies a file connector the statement may reference; false after
    /// reporting.</returns>
    /// <remarks>⛔ IT TAKES THE PARSE NODE, NEVER A STRING. Two operand shapes reach it: the
    /// <c>fileName</c> production (a bare <c>cobolWord</c> — CLOSE, READ, START, DELETE, DELETE FILE, UNLOCK,
    /// RETURN) and a <c>dataReference</c> (OPEN, SORT, MERGE and the SORT/MERGE USING/GIVING lists, whose
    /// positions share a production with a data-name or carry a trailing phrase the grammar keeps apart this way).
    /// The second overload screens the written shape through <see cref="ScreenFileNameOperand"/> FIRST, so no
    /// caller can hand the resolver a reference's glued <c>GetText()</c> — which is how <c>OPEN OUTPUT A OF B</c>
    /// opened the file <c>AOFB</c>, and how <c>SORT S OF X … USING F OF Y</c> dropped both qualifiers in
    /// silence.</remarks>
    public bool ResolveFile(Core.FileNameContext name, string verb, [NotNullWhen(true)] out FileModel? file,
                            bool admitsReportFile = false, string? statementRule = null) =>
        ResolveFileWord(name, verb, out file, admitsReportFile, statementRule);

    /// <summary>The <c>dataReference</c>-shaped file-name operand: <see cref="ScreenFileNameOperand"/>, then the
    /// base word resolves exactly as a <c>fileName</c> does.</summary>
    public bool ResolveFile(Core.DataReferenceContext operand, string verb, [NotNullWhen(true)] out FileModel? file,
                            bool admitsReportFile = false, string? statementRule = null)
    {
        file = null;
        return ScreenFileNameOperand(operand, verb) is { } word
            && ResolveFileWord(word, verb, out file, admitsReportFile, statementRule);
    }

    /// <summary>⛔ THE ONE FILE-NAME OPERAND SHAPE RULE. A file-name is a user-defined word that
    /// names a file connector, and nothing more may be written in its place: ISO §2023:8.4.2.2.2 prints the qualified
    /// formats of a data-name, a condition-name, an index-name, a paragraph-name, a screen-name, a record-key-name,
    /// LINAGE-COUNTER and the report counters, and a file-name appears in them only AS a qualifier (the
    /// <c>file-report-qualifier</c>) — it has no qualified format of its own, so <c>A OF B</c> in a file-name
    /// position names no file. Subscripting (§2023:8.4.2.3.1: "Subscripts are used when reference is made to an
    /// individual element within a table of like elements") and reference modification (§2023:8.4.3.3.1, "by specifying
    /// an identifier") are identifier decorations, and a special register is no user-defined word at all.
    /// <para>The production these positions share with a data-name is a superset parse, so this screen is where
    /// the narrower operand is refused BY NAME (COBOL2972), quoting the reference as written; the statement is
    /// not bound. A position that may hold EITHER a file-name or a data-name (the SORT subject, APPLY COMMIT's
    /// operand list) decides by the base word first and asks this only of the file reading.</para></summary>
    /// <returns>The base word when the operand is a bare file-name; null after reporting.</returns>
    public Core.CobolWordContext? ScreenFileNameOperand(Core.DataReferenceContext operand, string verb)
    {
        // The file-name of LINAGE-COUNTER OF file-name is a qualifier: the operand is the register, no file-name.
        if (operand.Register() == SpecialRegister.None && operand.cobolWord() is { } word && operand.dataReferenceSuffix().Length == 0)
            return word;
        using var _ = data.Edition.At(operand);
        data.Edition.Error(DiagnosticCatalog.FileNameOperandShape,
            $"{verb} '{WrittenSource.Of(operand)}' — a file-name is a user-defined word naming a file "
            + "connector, and is written alone: "
            + data.Edition.Edition.Cite(
                "§1985:IV.4.3.8.1 gives a file-name no qualified format (it appears there only as the qualifier of a "
                + "data-name or condition-name), and subscripting (§1985:IV.4.3.8.2.1) and reference modification "
                + "(§1985:IV.4.3.8.4.1) decorate data items, not file-names.",
                "ISO §2023:8.4.2.2.2 gives a file-name no qualified format (it appears there only as the file-report-qualifier "
                + "of another name), and subscripting (§2023:8.4.2.3.1) and reference modification (§2023:8.4.3.3.1) decorate "
                + "identifiers, not file-names.",
                "ISO §2002:8.4.1.1.1 gives a file-name no qualified format (it appears there only as the qualifier of another "
                + "name), and subscripting (§2002:8.4.1.2) and reference modification (§2002:8.4.2.3) decorate "
                + "identifiers, not file-names.",
                "ISO §2014:8.4.1.1.1 gives a file-name no qualified format (it appears there only as the qualifier of another "
                + "name), and subscripting (§2014:8.4.1.2) and reference modification (§2014:8.4.2.3) decorate "
                + "identifiers, not file-names.")
            + " Write the file-name as its SELECT clause spells it.");
        return null;
    }

    private bool ResolveFileWord(Antlr4.Runtime.ParserRuleContext written, string verb, [NotNullWhen(true)] out FileModel? file,
                                 bool admitsReportFile, string? statementRule)
    {
        using var atOperand = data.Edition.At(written);
        string name = written.GetText();
        string nameWritten = WrittenSource.Of(written);
        file = data.Symbols.IdentifyFile(written, report: true);
        if (file is not null)
        {
            data.State.ResolvedOperands.RecordFile(written, file);   // the file this operand names
            if (data.Edition.NoteCauseReportedAtEntry(file)) return false;   // reported where the file is described
            return (admitsReportFile || ScreenReportFileReference(file, verb, statementRule))
                && ScreenImplicitLinkageFileOperands(file, verb, written);
        }
        // §1985:X.1.3.8.2 GR3a: a nearer declaration of the spelling (this program's own data item) hides a container's GLOBAL file, and
        // then a SELECT of a containing program DOES give the name — the refusal says what the word names here instead.
        var hider = data.Symbols.Declared.FileNameHiddenBy(name);
        data.Edition.Error(DiagnosticCatalog.UndefinedReference,
            $"'{nameWritten}' is not defined as a file — {verb} names file-name-1 in its general format, and "
            + (hider is null
                ? "no SELECT or file description entry in this source element gives that name"
                : NameResolution.HidingClause(hider.Value, nameWritten, "file-name", data.Edition.Edition))
            + ", so the statement's reference "
            + $"identifies no resource ({data.Edition.Edition.Quoted()}). "
            + (hider is null ? "Check the spelling, or add the file to the FILE-CONTROL paragraph." : "Rename one of the two declarations."));
        return false;
    }

    private readonly HashSet<object> _fileOperandScreened = new(ReferenceEqualityComparer.Instance);

    /// <summary>⛔ AN INPUT-OUTPUT STATEMENT EVALUATES ITS FILE'S CLAUSE SUBSCRIPTS. A clause operand's subscript is evaluated where the
    /// statement identifies the operand (§2002:14.5.4; a LINAGE operand at the page the WRITE reaches, §2002:13.16.32.3 GR6b), so a subscript that
    /// runs steps (<see cref="PositionEvaluated"/>: a function activation, the §2023:15.4 temporary's store) runs them as operand evaluations of
    /// this statement, which then takes the activation site a RESUME from a condition they raise lands after (§2023:14.9.33.4 GR2 a)). A record
    /// of the file under such an occurs-depending table is read the same way (<see cref="DataNameOccurrences.EvaluatedOdoItems"/>).
    /// <para>The steps are a member of the program class that declares the file (<c>Lowering.Emit.ClauseSubscriptMembers</c>), which a statement of
    /// a contained program calls for a GLOBAL file.</para></summary>
    private void ScreenEvaluatedClauseOccurrences(FileModel file)
    {
        if (file.ClauseOccurrences.Any(o => o.Evaluates)
            || file.Records.Any(r => data.DataNameOccurrences.EvaluatedOdoItems.Contains(r) || data.DataNameOccurrences.IsUnderContainerTableEvaluatedAtReference(r)))
            data.Procedure.OperandEvaluations.Advance(data.Procedure.OperandEvaluations.Current.PlusClause());
    }

    /// <summary>⛔ THE IMPLICIT REFERENCES AN INPUT-OUTPUT STATEMENT MAKES THROUGH ITS FILE'S CLAUSES. Every statement that names the
    /// file (or its record) reads or updates the data items the file's own clauses name — the FILE STATUS item
    /// "is always updated to contain the value of the I-O status whenever the I-O status is updated" (§1985:VII.2.5.4 GR1), the
    /// RELATIVE KEY, ASSIGN USING, RECORD DEPENDING ON and LINAGE items likewise (<see cref="FileModel.ClauseOperandItems"/>, the one
    /// list of them) — so they contribute to the statement and are referenced by it, implicitly. A LINKAGE item the procedure division may
    /// not reference (§1985:X.5.1 GR4 "if, and only if"; §2023:13.7.3 SR4) is refused here as an OCCURS DEPENDING ON object is
    /// (<see cref="NameResolution.ScreenImplicitLinkageObjects"/>): without it the status is written to storage no USING operand addresses.</summary>
    /// <returns>true when the statement may reference every clause operand of <paramref name="file"/>; false after reporting.</returns>
    public bool ScreenImplicitLinkageFileOperands(FileModel file, string verb, Antlr4.Runtime.ParserRuleContext written)
    {
        ScreenEvaluatedClauseOccurrences(file);
        if (!data.Linkage.HasUnreferenceableLinkage) return true;
        foreach (var item in file.ClauseOperandItems)
        {
            if (data.Linkage.UnreferenceableLinkageRecord(item) is not { } record) continue;
            if (!_fileOperandScreened.Add(written)) return false;
            using var _ = data.Edition.At(written);
            data.Edition.Error(DiagnosticCatalog.LinkageItemNotReferenceable,
                $"{verb} '{file.DisplayName}' implicitly references '{item.DisplayName}', a data item named by a clause of the file's entry "
                + $"(its status, key, length or assigned name is read or updated by the statement), and '{item.DisplayName}' belongs to LINKAGE SECTION "
                + $"record '{record.DisplayName}': the procedure division may not reference it ({NameResolution.ImplicitLinkageRuleText(data.Edition.Edition)}). "
                + NameResolution.HeaderAdvice(record, data.Edition.Edition));
            return false;
        }
        return true;
    }

    /// <summary>⛔ THE ONE REPORT-FILE REFERENCE RULE — ISO §2023:13.4.5.3 SR9, stated a second time
    /// from the REPORT clause's side as §2023:13.18.46.3 SR3: "The subject of a file description entry that specifies a
    /// REPORT clause may be referenced in the procedure division only by the USE statement, the WHEN phrase of a
    /// PERFORM statement, the CLOSE statement, or the OPEN statement with the OUTPUT or EXTEND phrase." OPEN's INPUT / I-O half is COBOL2371;
    /// READ, START, DELETE, DELETE FILE, UNLOCK, a
    /// SORT / MERGE USING or GIVING file and WRITE of a report FD's record are refused alike, where they would compile clean and run against the report
    /// writer's file. <see cref="ResolveFile"/> asks it for every statement that is not in the list; the statements
    /// whose operand is not a file-name ask it themselves (SORT/MERGE USING/GIVING through ResolveFile with their
    /// own rule; WRITE §2023:14.9.51.3 SR12 and REWRITE §2023:14.9.35.3 SR11 on the file of the record they resolved — such a
    /// record is already refused at its entry, §2023:13.4.5.3 SR8 COBOL2578, and the statement's own rule is reported
    /// as well, because every rule a statement violates is).</summary>
    /// <returns>true when <paramref name="file"/> is not a report file; false after reporting.</returns>
    public bool ScreenReportFileReference(FileModel file, string verb, string? statementRule = null)
    {
        if (!file.IsReportFile) return true;
        data.Edition.Error(DiagnosticCatalog.ReportFileReference,
            $"{verb} '{file.DisplayName}' — '{file.DisplayName}' is a report file (its file description entry specifies "
            + "a REPORT clause), and "
            + data.Edition.Edition.CiteRule(
                "§1985:XIII.3.3.3 SR3: \"The subject of a file description entry that specifies a REPORT clause may be "
                + "referenced in the Procedure Division only by the USE statement, the CLOSE statement, or the OPEN statement "
                + "with the OUTPUT or EXTEND phrase\"",
                "§2023:13.4.5.3 SR9: \"The subject of a file description entry that specifies a "
                + "REPORT clause may be referenced in the procedure division only by the USE statement, the WHEN phrase "
                + "of a PERFORM statement, the CLOSE statement, or the OPEN statement with the OUTPUT or EXTEND phrase\"",
                "§2002:13.3.4.2 SR8: \"The subject of a file description entry that specifies a REPORT clause may be "
                + "referenced in the procedure division only by the USE statement, the CLOSE statement, or the OPEN statement "
                + "with the OUTPUT or EXTEND phrase\"",
                "§2014:13.4.4.2 SR8: \"The subject of a file description entry that specifies a REPORT clause may be "
                + "referenced in the procedure division only by the USE statement, the CLOSE statement, or the OPEN statement "
                + "with the OUTPUT or EXTEND phrase\"")
            + (string.IsNullOrEmpty(statementRule) ? "" : $"; {statementRule}")
            + ". A report file is written only through INITIATE, GENERATE and TERMINATE.");
        return false;
    }

    /// <summary>⛔ THE ONE <c>procedure-name</c> OPERAND RULE, reported for every statement
    /// whose general format prints that operand: PERFORM, GO TO (both formats), ALTER, RESUME AT and the
    /// SORT/MERGE INPUT/OUTPUT PROCEDURE phrases. The resolution itself is
    /// <see cref="Procedure.ProcedureTableBuilder.ResolveProcedureOperand"/> — §2023:8.4.2.2's in-section →
    /// global → section-name order, ONE implementation — and this is where its failure becomes a DIAGNOSTIC
    /// instead of a bound node.
    /// <para>⛔ THE STAGE WAS THE DEFECT. Eight sites each turned "this name resolves to nothing" into a
    /// <c>BoundUnsupported</c>, which the emitter renders as <c>NotImplemented.Run(...)</c>: a misspelled
    /// <c>PERFORM</c> COMPILED, shipped an assembly, and aborted the run unit with an unhandled .NET exception
    /// telling the user that WiseOwl COBOL had not implemented a feature — the diagnosis sent to the wrong party,
    /// at the wrong time, and on an unexecuted path never sent at all. ISO §2023:4.2.2 ¶2 puts violations of "the
    /// general formats and the explicit syntax rules" in the compile-time mechanism.</para>
    /// <para>The diagnostic is the EXISTING <see cref="DiagnosticCatalog.UndefinedReference"/> (COBOL1639)
    /// and no new code — "this source element defines no such name" is ONE rule (ISO §2023:8.4.2.1), and the
    /// procedure-name space is reported from the same place that already reports it for data-names and
    /// file-names. SORT uses this one message rather than a private copy.</para>
    /// <para>The scope half is quoted because it is the half a reader disbelieves: §2023:8.4.6.1 lists paragraph-name
    /// and section-name among the words that "may be referenced only by statements in the source element in
    /// which the user-defined word is declared", which is why a CONTAINED program's paragraph, and a sibling
    /// METHOD's, are correctly not found — a method definition begins with an identification division
    /// (§2023:11.7.1), so it is a contained source unit (§2023:3.165) and thus its own source element (§2023:3.164).
    /// ⛔ NOT §2023:11.7 ALONE, which is where the deleted <c>OoScopeHint</c> pointed: that clause is the
    /// METHOD-ID paragraph, and the only scoping rule it states (§2023:11.7.4 GR5) is about words defined in the
    /// method's DATA DIVISION — a real clause answering a different question.</para></summary>
    /// <param name="refText">The procedure-name as written, for the message.</param>
    /// <param name="head">Its head word (the qualifier stripped), for the data-name discrimination.</param>
    /// <param name="verb">The statement or phrase, e.g. "PERFORM" or "SORT INPUT PROCEDURE".</param>
    /// <param name="rule">The caller's own syntax rule quoted with its citation, or "" where the statement
    /// states none of its own (GO TO and ALTER rest on §2023:8.4.2.1 alone).</param>
    /// <param name="methodLocal">True inside a method body — resolution is confined there (ISO §2023:11.7).</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectProcedureName(string refText, string head, string verb, string rule, bool methodLocal)
    {
        bool isDataName = data.Symbols.DeclaresDataName(head, data.ActiveScope);
        data.Edition.Error(DiagnosticCatalog.UndefinedReference,
            $"{verb} '{refText}' names no procedure: no paragraph or section in this source element carries "
            + $"that name, so the reference identifies no resource ({EditionInfo.Designated(data.Edition.Edition.QuotedDash())}; "
            + data.Edition.Edition.Cite("§1985:IV.4.3.8.1 SRL2.6 — a paragraph-name or section-name \"may not be referenced from any other program\"",
                "§2023:8.4.6.1 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"",
                "§2002:8.4.5 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"",
                "§2014:8.4.5 — a paragraph-name or section-name \"may be referenced only by statements in the source element in which the user-defined word is declared\"")
            + ")"
            + (isDataName
                ? $"; '{head}' is declared as a DATA ITEM, and a procedure-name is a different class of "
                  + "user-defined word (" + data.Edition.Edition.CiteFrom2002("§2002:8.3.1.1.1", "§2023:8.3.2.2", y2014: "§2014:8.3.1.1.1") + ")"
                : "")
            + (methodLocal
                ? "; resolution inside a method is METHOD-LOCAL — a method definition begins with an "
                  + $"identification division ({data.Edition.Edition.CiteRuleFrom2002("§2002:11.6", "§2023:11.7.1", y2014: "§2014:11.7")}) so it is a "
                  + $"contained source unit ({data.Edition.Edition.CiteFrom2002("§2002:10.2", "§2023:3.165", y2014: "§2014:10.3")}) and therefore its own "
                  + $"source element ({data.Edition.Edition.CiteFrom2002("§2002:10.4", "§2023:3.164", y2014: "§2014:10.5")}: \"source unit excluding "
                  + "any contained source units\"), which is what the scope rule above is measured against — so the paragraphs of "
                  + "sibling methods and of the driver program are not visible here"
                : "")
            + (rule.Length > 0 ? $". {rule}" : ""));
        return false;
    }

    /// <summary>⛔ THE OTHER HALF OF §2023:8.4.2.1's "UNIQUELY identifies that resource": the
    /// reference names MORE than one procedure. <see cref="RejectProcedureName"/> above answers "no such name";
    /// this answers "which one?", and the two are separate diagnostics because a user sent to look for a
    /// missing paragraph will not find the second one they wrote.
    /// <para>Which rule broke decides which code and which repair the message can honestly offer.
    /// §2023:8.4.2.2.1 SR1 — "No other name has the identical spelling" — false with no rule-2-through-6 excuse
    /// means §2023:8.4.2.2.3 SR1's "sequence of qualifiers that precludes any ambiguity of reference" was owed and
    /// not written, which the user CAN supply (§2023:8.4.2.2.2 format 4, <c>paragraph-name IN section-name</c>) —
    /// unless the duplicated word is the section-name itself, which takes no qualifier at all. §2023:8.4.2.2.3 SR7 —
    /// "If explicitly referenced, a paragraph-name shall not be duplicated within a section" — admits no
    /// qualifier by construction, so the only repair is a rename, and telling the user to qualify would be
    /// telling them to write something the standard has no format for.</para>
    /// <para>Reported at the REFERENCE, never at the declaration: both rules are conditioned on the name being
    /// "explicitly referenced", so a program that declares a duplicate and never mentions it is conforming and
    /// shall compile (§2023:4.2.2 — an implementation "shall accept the syntax … for all standard language elements
    /// required by" the standard).</para></summary>
    /// <param name="ambiguity">The rule that failed, the spelling, and every declaration carrying it.</param>
    /// <param name="verb">The statement or phrase, e.g. "PERFORM" or "SORT INPUT PROCEDURE".</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectAmbiguousProcedureName(Procedure.ProcedureAmbiguity ambiguity, string verb)
    {
        string candidates = string.Join("; ", ambiguity.Candidates);
        if (ambiguity.Rule == Procedure.ProcedureAmbiguityRule.InSectionDuplicate)
        {
            data.Edition.Error(DiagnosticCatalog.ParagraphNameDuplicatedInSection,
                $"{verb} '{ambiguity.Name}': that paragraph-name is declared {ambiguity.Candidates.Count} times "
                + $"within section '{ambiguity.Section}' ({candidates}), "
                + data.Edition.Edition.Cite(
                    "and it is explicitly referenced here (§1985:IV.4.3.8.1 SRL2.6 — \"If explicitly referenced, a "
                    + "paragraph-name must not be duplicated within a section\"). No qualifier can separate the "
                    + "two: the qualification format of a paragraph-name gives it only its section-name as a qualifier "
                    + "(§1985:IV.4.3.8.1), and both declarations carry the same one — rename one of the paragraphs.",
                    "and it is explicitly referenced here (ISO §2023:8.4.2.2.3 SR7 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2023:8.4.2.2.2 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs.",
                    y2002: "and it is explicitly referenced here (ISO §2002:8.4.1.1.2 SR5 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2002:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs.",
                    y2014: "and it is explicitly referenced here (ISO §2014:8.4.1.1.2 SR7 — \"If explicitly referenced, a "
                    + "paragraph-name shall not be duplicated within a section\"). No qualifier can separate the "
                    + "two: §2014:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and "
                    + "both declarations carry the same one — rename one of the paragraphs."));
            return false;
        }
        if (ambiguity.Rule == Procedure.ProcedureAmbiguityRule.QualifiedParagraph)
        {
            data.Edition.Error(DiagnosticCatalog.AmbiguousProcedureName,
                $"{verb} '{ambiguity.Name} OF {ambiguity.Section}': the paragraph reference is not unique — "
                + $"{ambiguity.Candidates.Count} paragraphs named '{ambiguity.Name}' lie in sections named '{ambiguity.Section}' "
                + $"({candidates}) — so it identifies no one paragraph ({data.Edition.Edition.Quoted()}). "
                + data.Edition.Edition.Cite(
                    "§1985:IV.4.3.8.1 SRL2.1 requires that \"uniqueness must be established through a sequence of qualifiers which "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: the only "
                    + "qualifier a paragraph-name takes is its section-name (§1985:IV.4.3.8.1 format 2), and every candidate carries it. "
                    + "Rename one of the paragraphs or one of the sections.",
                    "" + data.Edition.Edition.CiteFrom2002("§2002:8.4.1.1.2 SR1", "§2023:8.4.2.2.3 SR1", y2014: "§2014:8.4.1.1.2 SR1") + " requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2023:8.4.2.2.2 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections.",
                    y2002: "§2002:8.4.1.1.2 SR1 requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2002:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections.",
                    y2014: "§2014:8.4.1.1.2 SR1 requires that \"uniqueness shall be established through a sequence of qualifiers that "
                    + "precludes any ambiguity of reference\", and the qualifier written does not separate these paragraphs: "
                    + "§2014:8.4.1.1.1 format 4 gives a paragraph-name only its section-name as a qualifier, and every candidate carries "
                    + "it. Rename one of the paragraphs or one of the sections."));
            return false;
        }
        data.Edition.Error(DiagnosticCatalog.AmbiguousProcedureName,
            $"{verb} '{ambiguity.Name}': the reference is not unique — this source element declares that name "
            + $"{ambiguity.Candidates.Count} times ({candidates}) — so it identifies no one procedure ({data.Edition.Edition.Quoted()}). "
            + data.Edition.Edition.Cite(
                "§1985:IV.4.3.8.1 SRL2.1 requires that \"uniqueness must be established through a sequence of qualifiers which "
                + "precludes any ambiguity of reference\" for each nonunique user-defined name that is explicitly referenced, and "
                + "SRL2.6 excuses only a paragraph-name referred to from within the same section, which this reference is not. "
                + "Write the qualifier — paragraph-name IN section-name, §1985:IV.4.3.8.1 format 2 — or rename one of the "
                + "declarations; a duplicated SECTION-name takes no qualifier at all and can only be renamed.",
                SameUniquenessRules("§2023:8.4.2.2.1", "§2023:8.4.2.2.2"),
                y2002: SameUniquenessRules2002,
                y2014: SameUniquenessRules("§2014:8.4.1.1", "§2014:8.4.1.1.1")));
        return false;
    }

    /// <summary>The words of §2023:14.9.49.3 SR3, which §2002:14.8.45.2 SR3 and §2014:14.9.45.2 SR3 print alike.</summary>
    private const string DeclarativeNoReference =
        "Within a declarative procedure, there shall be no reference to any nondeclarative procedures except in a RESUME statement";

    /// <summary>The PERFORM range's declaratives rule: <paramref name="clause"/> is the rule's designator in the edition
    /// (§2023:14.9.28.3 SR11, §2014:14.9.27.2 SR9, §2002:14.8.27.2 SR9, which word it alike).</summary>
    private static string PerformRangeDeclarativesRule(string clause) =>
        "\"When procedure-name-1 and procedure-name-2 are both specified and either is the name of a procedure in the "
        + "declaratives portion of the procedure division, both shall be procedure-names in the same declarative section\" "
        + $"({EditionInfo.Designated(clause)})";

    /// <summary>The PERFORM range's sequence rule: <paramref name="clause"/> is its designator in the edition
    /// (§2023:14.9.28.4 GR4, §2014:14.9.27.3 GR2, §2002:14.8.27.3 GR2, which word it alike).</summary>
    private static string PerformRangeSequenceRule(string clause) =>
        $"{clause} — \"all statements beginning with the first statement of procedure-name-1 and ending with the last "
        + "statement of procedure-name-2\"";

    /// <summary>The uniqueness-by-qualification sentences of §2023:8.4.2.2.1 (§2014:8.4.1.1 words them alike) as the 2014 and
    /// 2023 editions read them (kb/Work PB4950): <paramref name="clause"/> is the clause of the qualification rules and
    /// <paramref name="format4"/> the qualified-procedure-name format.</summary>
    private static string SameUniquenessRules(string clause, string format4) =>
        clause + " requires that \"uniqueness shall be established through qualification for each "
        + "user-defined name explicitly referenced, except as specified in rules 2 through 6\": rule 1 "
        + "(\"No other name has the identical spelling\") is false here, and rule 6 (\"The name is a "
        + "paragraph-name and the section containing the reference also contains the named paragraph\") "
        + "does not apply to this reference. Write the qualifier — paragraph-name IN section-name, "
        + format4 + " format 4 — or rename one of the declarations; a duplicated SECTION-name takes no "
        + "qualifier at all and can only be renamed.";

    /// <summary>The same sentences as §2002:8.4.1.1 and §2002:8.4.1.1.2 SR5 read them: the 2002 text has no rule that excuses a
    /// reference by the section it lies in; its SR5 says a paragraph-name "need not be qualified when referred to from within the
    /// same section".</summary>
    private const string SameUniquenessRules2002 =
        "§2002:8.4.1.1 requires that every user-defined name explicitly referenced \"shall be uniquely referenced\", "
        + "either because \"No other name has the identical spelling\" (rule 1), which is false here, or through "
        + "qualifiers (rule 6), and §2002:8.4.1.1.2 SR5 excuses only a paragraph-name referred to from within the same "
        + "section (\"A paragraph-name need not be qualified when referred to from within the same section\"), which this "
        + "reference is not. Write the qualifier — paragraph-name IN section-name, §2002:8.4.1.1.1 format 4 — or "
        + "rename one of the declarations; a duplicated SECTION-name takes no qualifier at all and can only be renamed.";

    /// <summary>⛔ ISO §2023:14.9.28.3 SR11 — the DECLARATIVES constraint on a <c>procedure-name-1 THRU
    /// procedure-name-2</c> range: "When procedure-name-1 and procedure-name-2 are both
    /// specified and either is the name of a procedure in the declaratives portion of the procedure division,
    /// both shall be procedure-names in the same declarative section."
    /// <para>⛔ ONE PREDICATE, BOTH HALVES. The rule has two failing shapes and a smallest-diff fix sees only
    /// the loud one: a range with ONE end in the declaratives (which the positional dispatcher runs off the end
    /// of the declarative section and into whatever physically follows — including the PERFORM itself, so the
    /// run unit dies of a stack overflow with no diagnostic), and a range whose two ends are in DIFFERENT
    /// declarative sections (which runs quietly and wrongly, since the two sections carry different USE
    /// dispatch). Both are "the two ends are not procedures of the same declarative section", so both are this
    /// one test — asked of the SECTION each end resolved from, never of pc arithmetic.</para>
    /// <para>The test is section IDENTITY, not name equality: <see cref="Procedure.SectionInfo"/> is the
    /// collected object, one per declarative section, so two sections that share a spelling (which
    /// §2023:8.4.2.2.1 would already have made an ambiguous reference) cannot pass by accident.</para>
    /// <para>⛔ CHECKED WHERE BOTH ENDS ARE STILL RESOLUTIONS. After <see cref="PcRange.Through"/> composes the
    /// range there is only a pc pair, and which section each end came from is gone — which is why the rule was
    /// implemented nowhere and why <see cref="Procedure.ResolvedProcedure"/> carries the section.</para>
    /// <para>Every edition: the rule is COBOL-85's PERFORM declaratives constraint carried unchanged through
    /// 2002/2014/2023, so there is no introduction gate and the diagnostic fires at every <c>--std</c>.</para></summary>
    /// <param name="first">The resolved procedure-name-1.</param>
    /// <param name="thru">The resolved procedure-name-2.</param>
    /// <param name="name1">Procedure-name-1 as written, for the message.</param>
    /// <param name="name2">Procedure-name-2 as written, for the message.</param>
    /// <param name="verb">The statement naming the range, for the message (PERFORM).</param>
    /// <returns>True when the range conforms; false HAVING REPORTED.</returns>
    public bool CheckDeclarativesRange(
        ResolvedProcedure first, ResolvedProcedure thru, string name1, string name2, string verb)
    {
        // Neither end is in the declaratives portion — SR11's antecedent ("either is the name of a procedure in
        // the declaratives portion") is false and the rule says nothing about the range.
        if (!first.IsDeclarative && !thru.IsDeclarative) return true;
        // Either end is: then BOTH shall be procedure-names in the SAME declarative section. One object.
        if (ReferenceEquals(first.Section, thru.Section)) return true;

        data.Edition.Error(DiagnosticCatalog.PerformRangeDeclaratives,
            $"{verb} '{name1}' THRU '{name2}': {Portion(first, name1)} and {Portion(thru, name2)}, so the range "
            + "straddles a boundary the standard does not admit — "
            + data.Edition.Edition.Cite(
                "\"Where procedure-name-1 and procedure-name-2 are both specified and either is the name of a procedure in "
                + "the declaratives portion of the Procedure Division, both must be procedure-names in the same declarative "
                + "section\" (§1985:VI.6.21.3 SR11)",
                PerformRangeDeclarativesRule("§2023:14.9.28.3 SR11"),
                y2002: PerformRangeDeclarativesRule("§2002:14.8.27.2 SR9"),
                y2014: PerformRangeDeclarativesRule("§2014:14.9.27.2 SR9"))
            + ". The range is a SEQUENCE of procedures ("
            + data.Edition.Edition.Cite(
                "§1985:VI.6.21.4 GR7 — control is transferred to \"the first statement of the specified set of statements\"",
                PerformRangeSequenceRule("§2023:14.9.28.4 GR4"),
                y2002: PerformRangeSequenceRule("§2002:14.8.27.3 GR2"),
                y2014: PerformRangeSequenceRule("§2014:14.9.27.3 GR2"))
            + "), and the procedures between the two ends here belong to a different USE "
            + "procedure, or to none. Perform the declarative range and the nondeclarative range separately, "
            + "or name two procedures of the one declarative section.");
        return false;
    }

    /// <summary>⛔ ISO §2023:14.9.49.3 SR3 and SR4 — the DECLARATIVES BOUNDARY on a procedure-name reference.
    /// A two-arm rule whose arms point in OPPOSITE directions, and each arm exempts a different verb:
    /// <list type="bullet">
    /// <item><b>SR3, OUT of a declarative</b> — "Within a declarative procedure, there shall be no reference to any
    /// nondeclarative procedures except in a RESUME statement." The reference is written inside a declarative
    /// section and names a procedure outside the declaratives portion.</item>
    /// <item><b>SR4, INTO a declarative section</b> — "Procedure-names within a declarative section may be
    /// referenced in a different declarative section or in a nondeclarative procedure only with a PERFORM
    /// statement." The reference names a procedure of a declarative section and is written anywhere outside THAT
    /// section.</item>
    /// </list>
    /// <para>Both are asked of SECTION IDENTITY (the collected <see cref="Procedure.SectionInfo"/> the reference is
    /// written in and the one the resolution carries), never of pc arithmetic.</para>
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md §3, "Declaratives reference boundary"): the standard asks of a
    /// syntax-rule violation only §2023:4.2.2's warning mechanism, so the SEVERITY is ours to choose, and the owner's
    /// precedence (ISO, then GnuCOBOL) settles it: an SR4 violation is an ERROR — a GO TO, ALTER or SORT/MERGE
    /// procedure phrase that enters a USE procedure from outside has no activating USE to return to (§2023:14.9.49.4
    /// GR7), and GnuCOBOL refuses it ("invalid reference … in DECLARATIVES") — while an SR3 violation is a
    /// WARNING, as GnuCOBOL's is: a PERFORM of a nondeclarative paragraph from a USE procedure is executable as
    /// written and is common in production source, which IBM Enterprise COBOL and Micro Focus accept outright.</para>
    /// <para>Every edition: both rules are COBOL-85's USE syntax rules carried unchanged into 2023.</para></summary>
    /// <param name="target">The resolved procedure.</param>
    /// <param name="referencingSection">The section containing the reference (null outside every section).</param>
    /// <param name="name">The procedure-name as written, for the message.</param>
    /// <param name="verb">The statement or phrase, for the message.</param>
    /// <param name="kind">Which statement writes the reference — PERFORM and RESUME are the two exemptions.</param>
    /// <returns>False HAVING REPORTED the SR4 error; true otherwise (including after the SR3 warning).</returns>
    public bool CheckDeclarativesBoundary(
        ResolvedProcedure target, SectionInfo? referencingSection, string name, string verb,
        ProcedureReferenceKind kind)
    {
        bool fromDeclarative = referencingSection is { IsDeclarative: true };
        // §1985:XV.3.2.3 SR3 — a procedure of a debugging section, referenced from outside the SET of debugging sections, by
        // ANY statement: the rule has no PERFORM exception. Only a compiled debugging section has procedures.
        if (target.Section is { IsDebugging: true } debugging && referencingSection is not { IsDebugging: true })
        {
            data.Edition.Error(DiagnosticCatalog.DebuggingProcedureReferenced,
                $"{verb} '{name}': '{name}' is a procedure of the debugging section '{debugging.Name}', and this statement is "
                + "outside the set of debugging sections; §1985:XV.3.2.3 SR3: \"Statements appearing outside of the set of "
                + "debugging sections must not reference procedure-names defined within the set of debugging sections.\"");
            return false;
        }
        // SR4 — a procedure of a declarative section, referenced from outside THAT section by anything but PERFORM.
        if (target.IsDeclarative && !ReferenceEquals(target.Section, referencingSection)
            && kind != ProcedureReferenceKind.Perform)
        {
            data.Edition.Error(DiagnosticCatalog.DeclarativeReferencedFromOutside,
                $"{verb} '{name}': '{name}' is a procedure of declarative section '{target.Section!.Name}', and this "
                + "statement is " + (fromDeclarative
                    ? $"in a different declarative section, '{referencingSection!.Name}'"
                    : "in the nondeclarative portion of the procedure division")
                + " — \"" + data.Edition.Edition.Cite(target.Section!.IsBeforeReporting
                        ? "Procedure-names associated with a USE BEFORE REPORTING statement" : "Procedure-names associated with a USE statement",
                    "Procedure-names within a declarative section", y2002: "Procedure-names within a declarative section",
                    y2014: "Procedure-names within a declarative section")
                + " may be referenced in a different declarative section or in a nondeclarative procedure only with a PERFORM "
                + "statement\" ("
                + EditionInfo.Designated((target.Section.IsBeforeReporting
                    ? new EditionCite("§2023:14.9.49.3 SR4", "§1985:XIII.4.9.4 GR3", Iso2002: "§2002:14.8.45.2 SR4", Iso2014: "§2014:14.9.45.2 SR4")
                    : new EditionCite("§2023:14.9.49.3 SR4", "§1985:VII.4.6.4 GR3", "§1985:VIII.4.8.4 GR3", "§1985:IX.4.8.4 GR3",
                        "§2002:14.8.45.2 SR4", "§2014:14.9.45.2 SR4")).AtEveryOrganization(data.Edition.Edition.Year))
                + "). A USE "
                + "procedure is entered by its USE dispatch or performed; PERFORM it, or move the shared code out of "
                + "the declaratives.");
            return false;
        }
        // SR3 — a nondeclarative procedure, referenced from inside a declarative procedure by anything but RESUME.
        // A debugging section has a rule of its own, §1985:XV.3.2.3 SR2.
        if (fromDeclarative && !target.IsDeclarative && kind != ProcedureReferenceKind.Resume)
            data.Edition.Warning(DiagnosticCatalog.DeclarativeReferencesNondeclarative,
                $"{verb} '{name}': '{name}' is in the nondeclarative portion of the procedure division, and this "
                + $"statement is in declarative section '{referencingSection!.Name}' — "
                + (referencingSection.IsDebugging ? DebuggingNoReference : NoReferenceRule(data.Edition.Edition, referencingSection)));
        return true;
    }

    private const string DebuggingNoReference =
        "\"Except in the USE FOR DEBUGGING statement itself, there must be no reference to any non-declarative procedure within "
        + "the debugging section\" (§1985:XV.3.2.3 SR2)";

    /// <summary>The edition's rule that a declarative procedure references no nondeclarative procedure, quoted and cited: COBOL-85
    /// states it for a USE BEFORE REPORTING section in the Report Writer module.</summary>
    private static string NoReferenceRule(EditionInfo edition, SectionInfo section) =>
        "\"" + edition.Cite("Within a declarative procedure, there must be no reference to any nondeclarative procedures",
            DeclarativeNoReference, y2002: DeclarativeNoReference, y2014: DeclarativeNoReference)
        + "\" ("
        + EditionInfo.Designated((section.IsBeforeReporting
            ? new EditionCite("§2023:14.9.49.3 SR3", "§1985:XIII.4.9.4 GR2", Iso2002: "§2002:14.8.45.2 SR3", Iso2014: "§2014:14.9.45.2 SR3")
            : new EditionCite("§2023:14.9.49.3 SR3", "§1985:VII.4.6.4 GR2", "§1985:VIII.4.8.4 GR2", "§1985:IX.4.8.4 GR2",
                "§2002:14.8.45.2 SR3", "§2014:14.9.45.2 SR3")).AtEveryOrganization(edition.Year))
        + ")";

    /// <summary>One end of a procedure range, described the way SR11 divides them: the declarative section it
    /// belongs to, or the nondeclarative portion (ISO §2023:14.3).</summary>
    private static string Portion(ResolvedProcedure end, string name) =>
        end.Section is { IsDeclarative: true } s
            ? $"'{name}' is a procedure of declarative section '{s.Name}'"
            : $"'{name}' is in the nondeclarative portion of the procedure division";

    /// <summary>⛔ ISO §2023:14.9.39.3 SR6 — "Condition-name-1 shall be associated with a conditional variable",
    /// the Format-4 <c>SET condition-name-1 … TO TRUE | FALSE</c> operand rule. COBOL has TWO kinds of
    /// condition-name (§2023:8.4.4): one associated with a CONDITIONAL VARIABLE (a level-88 entry) and one
    /// associated with the status of an EXTERNAL SWITCH (a SPECIAL-NAMES <c>ON STATUS IS</c> / <c>OFF STATUS
    /// IS</c> name, §2023:12.3.7). SR6 admits the first kind only — the second is set through Format 3,
    /// <c>SET mnemonic-name-1 TO ON|OFF</c>, whose SR5 requires an external switch "the status of which may be
    /// altered".
    /// <para>⛔ THE OLD MESSAGE DENIED THE FACT THE RULE TURNS ON. A switch-status name reached a
    /// <c>BoundUnsupported</c> reading "SET 'SW-ON' TO TRUE (not a condition-name)" — but SW-ON IS a
    /// condition-name; what it is not is a condition-name of a conditional VARIABLE, which is exactly what SR6
    /// says. Told it was not a condition-name at all, a user looks for a missing level-88 instead of reaching
    /// for Format 3. The rule's own discriminating case was also its silent one: it compiled clean and aborted
    /// the run unit.</para></summary>
    /// <param name="refText">The operand as written.</param>
    /// <param name="toTrue">Which phrase the group of <paramref name="refText"/> wrote: Format 4 prints
    /// <c>TO { TRUE | FALSE }</c> (§2023:14.9.39.2) and each group of a statement chooses its own, so the message
    /// quotes the one this operand's group wrote and never the other.</param>
    /// <param name="switchName">The implementor's external-switch name when the operand IS a switch-status
    /// condition-name, else null.</param>
    /// <param name="name">The operand's word, for the one query of what it is declared as; null for a
    /// special register (<see cref="ReferenceResolver.WrittenWordOf"/>), which names no word to look up.</param>
    /// <param name="nameAsWritten"><paramref name="name"/> as the programmer wrote it, the spelling a message prints.</param>
    /// <param name="qualifiers">The operand's qualifiers as written.</param>
    /// <param name="isProcedureName">Whether the operand's word names a paragraph or section (the binder holds the procedure table).</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectSetConditionName(string refText, bool toTrue, string? switchName, string? name, string? nameAsWritten,
        IReadOnlyList<string> qualifiers, bool isProcedureName)
    {
        string set = $"SET '{refText}' TO {(toTrue ? "TRUE" : "FALSE")}";
        // A level-88 entry of a type declaration DOES declare the word, so "no level-88 entry declares
        // it" would be false: the one query says what it is.
        var declared = switchName is null && name is not null
            ? data.Symbols.Declared.OtherThanData(name, qualifiers, data.ActiveScope) : null;
        if (name is not null && declared is { Kind: DeclarationKind.TypeDeclarationCondition
                or DeclarationKind.TypeName or DeclarationKind.TypeDeclarationMember })
            data.Edition.Error(DiagnosticCatalog.UndefinedReference,
                $"{set} — '{refText}' {declared.Value.DeclaredAs(refText, nameAsWritten ?? name, data.Edition.Edition)}, so the reference "
                + $"identifies no resource ({EditionInfo.Designated(data.Edition.Edition.Citation())}), and {SetConditionRule(data.Edition.Edition)} requires a condition-name associated with "
                + "a conditional variable.");
        else if (switchName is not null)
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{set} — '{refText}' IS a condition-name, but the SPECIAL-NAMES kind: it "
                + $"names the status of external switch {switchName} ("
                + data.Edition.Edition.Cite("§1985:VI.4.5.4 GR2). ",
                    "ISO §2023:12.3.7), and §2023:8.4.4.1 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ",
                    "ISO §2002:12.2.6), and §2002:8.4.3 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ",
                    "ISO §2014:12.3.6), and §2014:8.4.3 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ")
                + "\"" + data.Edition.Edition.Cite("Condition-name-1 must be associated with a conditional variable",
                    "Condition-name-1 shall be associated with a conditional variable",
                    y2002: "Condition-name-1 shall be associated with a conditional variable",
                    y2014: "Condition-name-1 shall be associated with a conditional variable") + "\" (" + SetConditionRule(data.Edition.Edition) + "), "
                + "so this operand is not admitted in Format 4. Set the switch through Format 3 — "
                + "SET <mnemonic-name> TO ON or OFF (SR5).");
        else if (data.Edition.NoteCauseReportedAtEntry(data.Forests.UnplacedEntryNamed(name)))
            return false;   // the entry may be the condition-name entry the statement needs: its level-number was refused
        else if (name is not null && WrongCategoryOf(name, qualifiers, declared, isProcedureName) is { } category)
            // ⛔ THE NAME IDENTIFIES A RESOURCE, AND IT IS NOT ONE THIS FORMAT TAKES. §1985:IV.4.3.8 asks that a reference
            // identify a resource (COBOL1639's rule); this one does, so "identifies no resource" would be false and would send the user to
            // the spelling. What is broken is SR6's category: the operand is the thing named here, and the format wants a condition-name.
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{set} — '{refText}' is {category}, not a condition-name associated with a conditional variable, which "
                + $"{SetConditionRule(data.Edition.Edition)} requires of the operand of Format 4; the name identifies a resource, but one of "
                + "the wrong category."
                + (category.StartsWith("a mnemonic-name", StringComparison.Ordinal)
                    ? " A mnemonic-name of an external switch is set through Format 3, SET mnemonic-name TO ON or OFF." : ""));
        else
            data.Edition.Error(DiagnosticCatalog.UndefinedReference,
                $"{set} — '{refText}' is not a condition-name: no level-88 entry and no "
                + "SPECIAL-NAMES switch-status name in this source element declares it, so the reference "
                + $"identifies no resource ({EditionInfo.Designated(data.Edition.Edition.Citation())}), and {SetConditionRule(data.Edition.Edition)} requires a condition-name "
                + "associated with a conditional variable.");
        return false;
    }

    /// <summary>SET Format 4's rule that condition-name-1 is associated with a conditional variable, in the edition's own
    /// text (kb/Work PB4950).</summary>
    private static string SetConditionRule(EditionInfo edition) =>
        edition.CiteRule("§1985:VI.6.23.3 SR6", "§2023:14.9.39.3 SR6", "§2002:14.8.35.2 SR6", "§2014:14.9.35.2 SR6");

    /// <summary>The category a Format-4 operand IS when its word names a resource that is no condition-name, as a noun
    /// phrase: a procedure-name, what <paramref name="declared"/> or <see cref="Declarations.NearestDeclaration"/> says it is
    /// declared as (a data item, an index-name, an alphabet-name, a file-name ...), or a symbolic-character, which that query leaves out
    /// because other operand positions take it. Null when
    /// the word names nothing, so the caller's COBOL1639 stands. A type declaration's member is no resource until a group is defined
    /// using the type (§2023:13.18.58.4 GR1), so it is the caller's earlier arm, never a category here.</summary>
    private string? WrongCategoryOf(string name, IReadOnlyList<string> qualifiers, DeclarationFact? declared, bool isProcedureName)
    {
        if (isProcedureName) return "a procedure-name (a paragraph-name or section-name)";
        if ((declared ?? data.Symbols.Declared.NearestDeclaration(name, qualifiers)) is { } fact)
            return fact.ClassPhrase(data.Edition.Edition);
        return data.Symbols.DeclaresConfigurationName(NameClasses.SymbolicCharacter, name)
            ? "a symbolic-character (a SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph)" : null;
    }

    /// <summary>The CORRESPONDING group-operand rule, ONE screen for its three spellings, each
    /// asked as ITS OWN <see cref="CorrespondingOperandRule"/> row rather than as a shared approximation:
    /// MOVE §2023:14.9.25.3 SR12 — "Identifier-3 and identifier-4 shall specify group data items and shall not be
    /// reference-modified" — and ADD §2023:14.9.2.3 SR6 / SUBTRACT §2023:14.9.44.3 SR6 — "Identifier-4 and identifier-5
    /// shall be alphanumeric group items, national group items, variable-length groups, or strongly-typed group
    /// items and shall not be described with level-number 66." The two spellings differ (only the arithmetic
    /// ones exclude level-66 and enumerate the admitted group kinds), so the message names the rule the CALLER
    /// is under rather than reciting all three at everyone.
    /// <para>⛔ THE ADMITTED KINDS ARE A SET, AND THE SCREEN ASKS THE SET. This read
    /// <c>if (item.IsGroup) return true;</c> — a boolean where SR6 names FOUR of the five group kinds — so a
    /// <c>GROUP-USAGE BIT</c> group was admitted to ADD and SUBTRACT CORRESPONDING, and the statement then ran
    /// as a SILENT NO-OP: §2023:14.7.6 GR3 requires both items of an implied pair to be numeric and every child of
    /// a bit group is category boolean, which is precisely WHY SR6 leaves bit groups out. MEASURED at
    /// <c>--std 2023</c>: <c>SUBTRACT CORRESPONDING SRC FROM DST</c> over two <c>GROUP-USAGE BIT</c> groups
    /// compiled, ran and changed nothing. MOVE's SR12 admits every group kind — NOTE 5 under §2023:14.9.25.4 GR11
    /// processes bit and national groups "as group items" for MOVE CORRESPONDING — so the fix is NOT a stricter
    /// screen for all three verbs but the rule's own set, per verb.</para>
    /// <para>⛔ AND THE LEVEL-66 ARM IS SR6'S, NOT SR12'S. Its message quoted "shall not be described with
    /// level-number 66" under whatever <c>clause</c> the caller passed, so a <c>MOVE CORRESPONDING</c> over a
    /// RENAMES entry attributed to §2023:14.9.25.3 SR12 eight words SR12 does not contain — a citation that passes
    /// <c>cite.py --check</c> on the arithmetic spelling and is false on the MOVE one. ("A RENAMES entry is not a group data item" is not an SR12 reason either: false
    /// for the THROUGH form, which GR2 makes one.)</para>
    /// <para>⛔ THE LEVEL-66 CASE GETS ITS OWN REASON — AND ONLY WHERE THE RULE GIVES ONE. The
    /// arithmetic SR6 excludes level 66 BY NAME, asked of <see cref="Place.DenotedItem"/> so the non-THROUGH
    /// alias (which resolves to data-name-2's place) cannot slip past it. MOVE's SR12 names no level number: a
    /// THROUGH alias IS an alphanumeric group item (§2023:13.18.45.4 GR2) and is admitted, and a non-THROUGH alias is
    /// judged by data-name-2's attributes (GR1).</para>
    /// <para>⛔ AND THE OPERAND IS A <see cref="Place"/>, NOT A <see cref="DataItem"/>, BECAUSE SR12's SECOND
    /// HALF IS ABOUT THE REFERENCE. "…and shall not be reference-modified" cannot be asked of
    /// the resolved item: a reference modifier rides on the <see cref="RefModPlace"/> DECORATOR and
    /// <c>PlaceDecorator.Item</c> answers with the INNER item, so a ref-modified group would pass the group test
    /// and the prohibition would go unchecked. The access-path factory (<c>CorrOperand.Create</c>'s default arm) is no substitute: its
    /// storage-shape message names neither the rule nor reference modification, and as it switches on <c>Place.Undecorated</c>,
    /// <c>MOVE CORRESPONDING G1(1:3) TO G2</c> would silently move the WHOLE group with the modifier discarded. The
    /// arithmetic spellings need no separate rule for it: §2023:8.4.3.3.4 GR6 makes the result of reference
    /// modification an ELEMENTARY data item ("The unique data item is considered to be an elementary data item
    /// without the JUSTIFIED clause"), which is none of the four group kinds their SR6 admits.</para></summary>
    /// <param name="operand">The resolved operand, DECORATIONS INTACT.</param>
    /// <param name="refText">The operand as written, for the message.</param>
    /// <param name="rule">The CALLER's own row — its clause, its admitted group kinds, and whether its text
    /// names level-66 (see <see cref="CorrespondingOperandRule"/>).</param>
    /// <returns>true when the operand is admitted.</returns>
    public bool CheckCorrespondingGroupOperand(Place operand, string refText, CorrespondingOperandRule rule)
    {
        using var atOperand = data.Edition.On(operand);
        for (Place p = operand; p is PlaceDecorator d; p = d.Inner)
            if (d is RefModPlace)
            {
                data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                    $"{rule.Verb} CORRESPONDING operand '{refText}' is reference-modified — the operands of a "
                    + "CORRESPONDING statement are group items, and reference modification yields an "
                    + "elementary data item ("
                    + data.Edition.Edition.Cite(
                        "§1985:IV.4.3.8.4.4 GR2: the item \"is operated upon for purposes of reference modification as if it were "
                        + "redefined as an alphanumeric data item\"",
                        "ISO §2023:8.4.3.3.4 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"",
                        "ISO §2002:8.4.2.3.3 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"",
                        "ISO §2014:8.4.2.3.3 GR6: \"The unique data item is considered to be an elementary data item without the JUSTIFIED clause\"")
                    + $"), so it is not one ({EditionInfo.Designated(rule.ClauseAt(data.Edition.Edition))}). "
                    + "Name the group itself, or MOVE the modified reference to a matching item.");
                return false;
            }
        // ⛔ THE 1985 TEXT FORBIDS WHAT THE LATER EDITIONS' VERB RULES DO NOT, FOR ALL THREE VERBS.
        // §1985:VI.6.4.3 GR3 — "The description of D1 and D2 must not contain level-number 66, 77, or 88 or the USAGE
        // IS INDEX clause" — governs MOVE, ADD and SUBTRACT CORRESPONDING alike, so it is asked of every row at COBOL-85
        // and is the edition rule beside the per-verb rows, not a row's field. Level 77 and 88 never name a group, so
        // what reaches here is a level-66 entry (the DENOTED item, as below) and a group whose OWN entry
        // carries the USAGE IS INDEX clause (a group's USAGE reaches its elementary items, not a subordinate group:
        // §2023:13.18.60.4 GR1).
        if (data.Edition.Edition.CorrespondingBarsRenamesAndIndex && Level85Forbidden(operand) is { } what)
        {
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{rule.Verb} CORRESPONDING operand '{refText}' {what} — \"The description of D1 and D2 must not "
                + "contain level-number 66, 77, or 88 or the USAGE IS INDEX clause\" (§1985:VI.6.4.3 GR3)");
            return false;
        }
        // ⛔ "DESCRIBED WITH LEVEL-NUMBER 66" IS AN IDENTITY QUESTION, SO IT ASKS THE DENOTED ITEM.
        // The non-THROUGH alias resolves to data-name-2's own place (§2023:13.18.45.4 GR1), whose Item is data-name-2 —
        // asked of Item, `ADD CORRESPONDING ALIAS-OF-GROUP TO G` passed SR6's "shall not be described with
        // level-number 66" because the entry it asked about was the 05, not the 66. DenotedItem is the entry the
        // NAME denotes (Place.DenotesAs), for both RENAMES forms.
        if (rule.ExcludesLevel66 && operand.DenotedItem?.Renames is not null)
        {
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{rule.Verb} CORRESPONDING operand '{refText}' is described with level-number 66 — the "
                + $"operands \"shall not be described with level-number 66\" ({EditionInfo.Designated(rule.ClauseAt(data.Edition.Edition))})");
            return false;
        }
        // ⛔ AND WHERE THE RULE DOES NOT NAME LEVEL 66, A LEVEL-66 ENTRY IS JUDGED BY WHAT IT IS.
        // MOVE's SR12 asks only for "group data items", and §2023:13.18.45.4 GR2 — "When the THROUGH phrase is
        // specified, data-name-1 defines an alphanumeric group item that includes all elementary items" — makes a
        // THROUGH alias exactly that; GroupKindsOf answers Alphanumeric for it. Refusing EVERY
        // level-66 operand by name under SR12 would reject legal source, as SR12 names no level number. The
        // non-THROUGH alias takes data-name-2's attributes (GR1), so it is a group exactly when data-name-2 is.
        DataItem item = operand.Item;
        GroupKinds kinds = ItemCategory.GroupKindsOf(item);
        if ((kinds & rule.Admitted) != GroupKinds.None) return true;
        if (kinds is GroupKinds.None)
        {
            ReportElementaryCorrespondingOperand(refText, rule);
            return false;
        }
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            // The kind IS a group kind, and the rule names a narrower set: say which kind it is and which the
            // rule admits, because "shall be group items" would be a false explanation of a group's refusal.
            $"{rule.Verb} CORRESPONDING operand '{refText}' is {ItemCategory.Face(item, data.Edition.Edition)} — the operands shall "
              + $"be {ItemCategory.Spell(rule.Admitted)} ({EditionInfo.Designated(rule.ClauseAt(data.Edition.Edition))})");
        return false;
    }

    /// <summary>The refusal of an elementary operand of a CORRESPONDING statement, an intrinsic function's value included.</summary>
    public void ReportElementaryCorrespondingOperand(string refText, CorrespondingOperandRule rule) =>
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"{rule.Verb} CORRESPONDING operand '{refText}' is an elementary item — both operands shall be "
            + $"group items ({EditionInfo.Designated(rule.ClauseAt(data.Edition.Edition))})");

    /// <summary>What in the operand's description §1985:VI.6.4.3 GR3 forbids, as a phrase for the message, or null.</summary>
    private static string? Level85Forbidden(Place operand)
    {
        if (operand.DenotedItem?.Renames is not null) return "is described with level-number 66";
        // The operand's OWN entry only: a group-level USAGE "applies to each elementary item in the
        // group" (§1985:VI.5.14.4 GR1), not to a subordinate group, whose own entry carries no USAGE clause.
        if (operand.Item.Written?.Get<WrittenUsageClause>()?.Usage is Usage.Index) return "is described with the USAGE IS INDEX clause";
        return null;
    }

    /// <summary>⛔ THE ONE <c>record-name-1</c> OPERAND RULE, shared by the three statements whose general
    /// format prints that operand: WRITE (ISO §2023:14.9.51.3 SR5), REWRITE (§2023:14.9.35.3 SR1) and RELEASE
    /// (§2023:14.9.32.3 SR1). All three say the same thing — the operand shall be "the name of a logical record" in
    /// a file description entry, and it "may be qualified". Returns the owning file, or false HAVING REPORTED;
    /// the shape is <see cref="ResolveFile"/>'s, so a fourth verb naming a record inherits the rule instead of
    /// re-deriving it.
    /// <para>⛔ THE PREDICATE IS IDENTITY, NOT CONTAINMENT. A containment predicate
    /// walks the reference's data item UP to its top-level 01
    /// (<c>while (root.Parent is { } p) root = p;</c>) and asks whether THAT ROOT is one of a file's records,
    /// so what it enforces is <i>the reference lies somewhere INSIDE a record</i>. Every
    /// subordinate item of a record passes it, at all three verbs, silently: on an 8-byte SD whose record is
    /// <c>05 SR-KEY PIC X(3) / 05 SR-DATA PIC X(5)</c>, <c>RELEASE SR-DATA</c> would compile with no diagnostic at
    /// any <c>--std</c> and inject SR-DATA's 5-byte image, space-extended to the SD's 8, into the sorted
    /// result as a record the program never released — the released width is taken from the REFERENCE, so a
    /// wrong operand produces a wrong-WIDTH record rather than anything loud. The upward walk survives here as
    /// the EXPLANATION rather than the verdict: naming the record the operand is subordinate to is the one
    /// thing that tells the user what to write instead.</para>
    /// <para>⛔ AND record-name-1 IS NOT AN IDENTIFIER, so it is not reference-modifiable. A record-name is a
    /// user-defined word (§2023:8.3.2.2.25, "A record-name identifies a record described in a record description
    /// entry"), and §2023:5.2.4's operand table gives that operand type — "User-defined word, including
    /// qualification and subscripting if needed" — qualification and subscripting, and nothing else.
    /// §2023:8.4.3.3.3 SR5 permits reference modification only "anywhere an identifier referencing a data item of
    /// class alphanumeric, boolean, or national is permitted", and its NOTE spells the consequence out:
    /// "Because the references to data items are restricted to identifiers, where data-name-n is used in a
    /// general format or syntax rule, then reference-modification is not permitted." The printed RELEASE format
    /// (rendered from the PDF, not read from the OCR) writes <c>record-name-1</c>, not <c>identifier-1</c>.
    /// A reference modifier rides on the <see cref="RefModPlace"/> DECORATOR and leaves <see cref="Place.Item"/>
    /// untouched, which is precisely why the containment test could not see it: <c>RELEASE SRT-REC(1:3)</c>
    /// released a 3-byte record into an 8-byte sort file.</para>
    /// <para>The diagnostic is the EXISTING <see cref="DiagnosticCatalog.StatementOperandRule"/> (COBOL1757)
    /// and no new code: that descriptor's own contract is that "the CODE is the identity of the MECHANISM (a
    /// bind-time operand refusal), the MESSAGE carries the rule", and this IS that mechanism. ISO §2023:4.2.2 ¶2
    /// puts the indication at compile time; before this, WRITE and REWRITE staged it to
    /// <c>BoundUnsupported</c>, so <c>WRITE WS-REC</c> got a COBOL1756 deferral WARNING — the compiler's own
    /// gap — for what is the source's error.</para></summary>
    /// <param name="recordReference">The operand as written: the record-name reference whose file this resolves (recorded for the
    /// post-bind reader) and the text the messages quote.</param>
    /// <param name="record">The resolved operand.</param>
    /// <param name="verb">WRITE | REWRITE | RELEASE.</param>
    /// <param name="rule">The caller's own syntax rule, quoted verbatim with its citation.</param>
    /// <param name="containedRule">The caller's own rule for a record-name "defined in a containing program and
    /// … referenced in a contained program" (WRITE §2023:14.9.51.3 SR21, REWRITE §2023:14.9.35.3 SR3), quoted verbatim, or null for a
    /// verb that has none: RELEASE, which is no input-output statement (<see cref="InputOutputStatementForms"/>), so §2023:13.18.27.3 SR3
    /// does not reach it either and a GLOBAL record of a containing program's sort file is a record it may name.</param>
    /// <param name="file">The owning file when this returns true.</param>
    /// <returns>true when the reference IS a logical record of a file description entry visible here.</returns>
    /// <remarks>⛔ A RECORD CAN BE VISIBLE WHEN ITS FILE IS NOT. §2023:13.18.27.3 SR1b lets a
    /// file-section level-1 entry carry its OWN GLOBAL clause, which makes the record-name a global name
    /// (§2023:13.18.27.4 GR1) under an FD that has none — so a contained program resolves the record, but the file stays
    /// the container's alone, and SR21 / SR3 are exactly the rule for that case ("the file description entry … shall
    /// contain a GLOBAL clause"). The record is found in <see cref="InheritedGlobals.ContainerLocalFiles"/> and refused BY
    /// THAT RULE, not by the "not a logical record of any file description entry" arm below, whose reason would be false
    /// and would become a silent acceptance the day that arm learns about global records.</remarks>
    public bool ResolveRecordName(Core.DataReferenceContext recordReference, Place record, string verb, string rule, string? containedRule,
                                  [NotNullWhen(true)] out FileModel? file)
    {
        using var atOperand = data.Edition.At(recordReference);
        file = null;
        string refText = WrittenSource.Of(recordReference);
        for (Place p = record; p is PlaceDecorator d; p = d.Inner)
            if (d is RefModPlace)
            {
                data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                    $"{verb} '{refText}' — record-name-1 is a record-name, not an identifier, so it shall not "
                    + "be reference-modified: "
                    + data.Edition.Edition.Cite(
                        "§1985:IV.4.3.8.4.2 prints the reference modifier after a data-name or a function-identifier, and a record-name "
                        + "\"may be qualified\" and no more",
                        "ISO §2023:5.2.4 gives a \"User-defined word, including qualification and subscripting if needed\" those two "
                        + "decorations and no other, and §2023:8.4.3.3.3 SR5 permits reference modification only \"anywhere an identifier "
                        + "referencing a data item of class alphanumeric, boolean, or national is permitted\"",
                        "ISO §2002:5.1.3 gives a \"User-defined word, including qualification and subscription if needed\" those two "
                        + "decorations and no other, and §2002:8.4.2.3.2 SR5 permits reference modification only \"anywhere an identifier "
                        + "referencing a data item of class alphanumeric, boolean, or national is permitted\"",
                        "ISO §2014:5.2.3 gives a \"User-defined word, including qualification and subscription if needed\" those two "
                        + "decorations and no other, and §2014:8.4.2.3.2 SR5 permits reference modification only \"anywhere an identifier "
                        + "referencing a data item of class alphanumeric, boolean, or national is permitted\"")
                    + $". {rule}. Write the record-name "
                    + "alone; to send part of a record, use the FROM phrase or a MOVE.");
                return false;
            }
        if (data.Symbols.Files.FileWhoseRecordIs(record.Item) is { } owner) 
        {
            file = Recorded(owner);
            return !data.Edition.NoteCauseReportedAtEntry(owner);  // (reported where the file is described)
        }
        if (data.State.Inherited.ContainerLocalFiles.FirstOrDefault(f => f.HoldsRecord(record.Item)) is { } hiddenFile)
        {
            // The containing-program rule begins at 2002 (§2002:13.16.25.2 SR3). COBOL-85 has none: a global name "may be
            // referenced" by every contained program "without describing it again" (§1985:X.4.6.4 GR2), the record-name
            // statements ask only that record-name-1 be a logical record of the file, so the record
            // resolves to the containing program's file and its one connector.
            if (containedRule is null || !data.Edition.Edition.ContainedInputOutputNeedsGlobalFile)
            {
                file = Recorded(hiddenFile);
                return true;
            }
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{verb} '{refText}' — '{refText}' is a logical record of '{hiddenFile.DisplayName}', which a containing "
                + "program describes without the GLOBAL clause; the record's own GLOBAL clause (ISO §2023:13.18.27.3 SR1b) "
                + $"makes the record-name visible here, not the file. {containedRule}. Specify GLOBAL in the file "
                + $"description entry of '{hiddenFile.DisplayName}', or write the {verb} in the program that describes it.");
            return false;
        }
        // §1985:X.1.3.8.2 GR3a: this program's own data item of the spelling hides a container's GLOBAL record-name, so the operand
        // names the data item and the refusal says so, never that no file description entry has such a record.
        if (record.Item.CobolName is { } recordName && data.Symbols.Declared.RecordNameHiddenBy(recordName) is { } hider)
        {
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{verb} '{refText}' — {rule}; "
                + NameResolution.HidingClause(hider, refText, "record-name", data.Edition.Edition)
                + $", so '{refText}' is not a logical record of a file description entry visible here. Rename one of the two declarations.");
            return false;
        }
        DataItem root = record.Item.Root;
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"{verb} '{refText}' — {rule}"
            + (!ReferenceEquals(root, record.Item) && data.Symbols.Files.FileWhoseRecordIs(root) is { } containing
                ? $"; '{refText}' is subordinate to '{root.DisplayName}', which is the logical record of "
                  + $"'{containing.DisplayName}' — name that record, not one of its items"
                : $"; '{refText}' is not a logical record of any file description entry"));
        return false;

        // The file record-name-1 is a logical record of, recorded for the post-bind reader.
        FileModel Recorded(FileModel owning)
        {
            data.State.ResolvedOperands.RecordItem(recordReference, record.Item);
            data.State.ResolvedOperands.RecordFile(recordReference, owning);
            return owning;
        }
    }

    /// <summary>Refuse a counter register written as record-name-1: LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER are integer data items
    /// (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1), never a record, and two of them have no place <see cref="ResolveRecordName"/> could be
    /// asked about. True when it was refused. <paramref name="rule"/> is the statement's own rule.</summary>
    public bool RefuseCounterAsRecordName(Core.DataReferenceContext recordReference, string verb, string rule)
    {
        using var atOperand = data.Edition.At(recordReference);
        if (recordReference.Register() == SpecialRegister.None) return false;
        string refText = WrittenSource.Of(recordReference);
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"{verb} '{refText}' — {rule}; '{refText}' is a counter, an integer data item, not a logical record of any file description entry");
        return true;
    }

    /// <summary>ISO §2023:14.9.32.3 SR1's SECOND half — "…in a SORT-MERGE file description entry". The first half
    /// ("shall be the name of a logical record", and its no-reference-modification corollary) is
    /// <see cref="ResolveRecordName"/>'s, shared with WRITE and REWRITE; this is the part RELEASE alone has,
    /// and it is asked only of a reference that already IS a logical record — so <paramref name="file"/> is
    /// never null; the "this name is not a record of any file description entry" arm lives in the
    /// one place that can also say WHICH record the operand was subordinate to. The check is made at compile
    /// time, so a path the flow skips still reports it.</summary>
    public bool CheckReleaseRecord(FileModel file, string refText)
    {
        if (file.IsSortMerge) return true;
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"RELEASE '{refText}' — record-name-1 shall be the name of a logical record in a sort-merge (SD) "
            + $"file description entry ({data.Edition.Edition.CiteRuleByChain("§2023:14.9.32.3 SR1", y2002: "§2002:14.8.30.2 SR1", y2014: "§2014:14.9.30.2 SR1")}); '{refText}' is a record of '{file.DisplayName}', "
            + "which is described by an FD");
        return false;
    }

    /// <summary>ISO §2023:14.9.34.3 SR1 — "File-name-1 shall be described by a sort-merge file description entry in
    /// the data division." The RETURN twin of <see cref="CheckReleaseRecord"/>. The
    /// "not declared at all" case is NOT this rule and never reaches here: it is
    /// <see cref="ResolveFile"/>'s §2023:8.4.2.1 verdict, and conflating the two told a user whose file simply had
    /// an FD that the name was undefined.</summary>
    public bool CheckReturnFile(FileModel file)
    {
        if (file.IsSortMerge) return true;
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
            $"RETURN '{file.DisplayName}' — file-name-1 shall be described by a sort-merge (SD) file description "
            + $"entry in the data division ({data.Edition.Edition.CiteRuleByChain("§2023:14.9.34.3 SR1", y2002: "§2002:14.8.32.2 SR2", y2014: "§2014:14.9.32.2 SR1")}); this file is described by an FD");
        return false;
    }

    /// <summary>A SORT/MERGE operand list the statement's GENERAL FORMAT does not print —
    /// §2023:14.9.24.2's MERGE format prints <c>USING file-name-2 {file-name-3}…</c> (two names minimum) and
    /// requires one of <c>OUTPUT PROCEDURE</c> or <c>GIVING</c>; §2023:14.9.40.3's table-sort rules fix what a key
    /// may be. ISO §2023:4.2.2 ¶2 puts violations of "the general formats and the explicit syntax rules" in the
    /// compile-time warning mechanism, so these are compile-time diagnostics, not run-time louds.</summary>
    public bool RejectStatementOperand(string message)
    {
        data.Edition.Error(DiagnosticCatalog.StatementOperandRule, message);
        return false;
    }

    /// <summary>⛔ THE ONE ENTRY for the <c>SEARCH ALL</c> Format-2 operand rules, ISO §2023:14.9.37.3 SR7–SR13
    /// — seven consecutive syntax rules that read the same two things and so were unenforced
    /// together. The rules themselves live in <see cref="SearchAllFormat2Rules"/> because they are predicates over
    /// a MODEL (the ordered OCCURS KEY phrase, and the WHEN decomposed into its Format-2 operands) rather than
    /// field tests, and the model is what makes the next Format-2 rule a predicate instead of a tree walk; this
    /// entry keeps the check catalog's single front door.
    /// <para>It takes a PARSE CONTEXT, unlike its neighbours here, and it has to: SR8 and SR9 are rules about the
    /// subscript AS WRITTEN — "shall be subscripted by the first index-name … shall not be followed by a '+' or a
    /// '–'" — a fact the bound operand has already erased. The <see cref="ReferenceResolver"/> comes from the
    /// caller for the same reason (the raw subscript segments are its to read), and so does the
    /// <see cref="ConditionBinder"/>: SR9 and SR11 are rules about WHICH level-88 a WHEN operand names, which is
    /// ISO §2023:8.4.2.2 Format 2's question and is answered in exactly one place — <c>ConditionBinder.ConditionOf</c>
    /// (the screen does not answer it again by base word).</para></summary>
    public bool CheckSearchAllFormat2(Core.SearchAllStatementContext s, DataItem table, ReferenceResolver refs,
                                     ConditionBinder conditions) =>
        new SearchAllFormat2Rules(data, refs, this, conditions).Check(s, table);

    /// <summary>⛔ THE ONE RESOLUTION AND SCREEN OF SEARCH's <c>identifier-1</c>, ISO §2023:14.9.37.3 SR1–SR3 — the
    /// three ALL-FORMATS rules, which are three predicates over the SAME thing: the reference as written.
    /// Both formats call it, because both print the same operand.
    /// <para>⛔ THE RESOLUTION IS HALF THE FIX AND IT IS THE HALF THAT WAS A WRONG ANSWER. Both binder arms read
    /// <c>dref.cobolWord()</c> — the BASE WORD — and then took <c>candidates.FirstOrDefault(i =&gt; i.IsTable)</c>,
    /// so with two groups each declaring a table <c>E</c>, <c>SEARCH E IN G2</c> searched whichever <c>E</c> was
    /// declared FIRST and quietly produced the wrong answer on legal, unambiguous COBOL; swapping the two
    /// declarations was the whole difference between right and wrong. §2023:8.4.2.2 makes qualification the thing that
    /// establishes uniqueness, and §2023:14.9.37.4 GR1 ("The SEARCH statement automatically varies the first or only
    /// index associated with identifier-1") fixes the expected answer: for a qualified reference, identifier-1 is
    /// the QUALIFIED table. <see cref="ReferenceResolver.ResolveTableOperand"/> is that one resolution.</para>
    /// <para>Staging: every verdict here is a COMPILE-TIME diagnostic (ISO §2023:4.2.2 ¶2), never a
    /// <c>BoundUnsupported</c> run-time loud, which would tell the user WiseOwl COBOL had not implemented
    /// a feature, on a program that still compiled and shipped, and say nothing at all on an unexecuted path.
    /// SR1, SR2's second sentence and SR3 report and let the
    /// bind CONTINUE, so one compile reports every violation it can see; only SR2's first sentence returns null,
    /// because without a table there is nothing left to bind.</para></summary>
    /// <param name="dref">identifier-1 as written.</param>
    /// <param name="verb">"SEARCH" or "SEARCH ALL", for the message.</param>
    /// <param name="refs">The resolver whose §2023:8.4.2.2 matcher settles the qualification.</param>
    /// <returns>The table identifier-1 names with the subscripts it wrote, or null after reporting when the statement cannot bind.</returns>
    public ReferenceResolver.TableOperand? ResolveSearchTable(Core.DataReferenceContext dref, string verb, ReferenceResolver refs)
    {
        using var atOperand = data.Edition.At(dref);
        string written = WrittenSource.Of(dref);
        if (refs.ResolveTableOperand(dref) is not { } operand)
        {
            // A name identifying no item is already reported (COBOL1639 — §2023:8.4.2.1 "In order to use a
            // resource, a statement shall contain a reference that uniquely identifies that resource"). What is
            // left is a reference that identifies a resource with NO data description — a special register — and
            // the rule it violates is SR2's first sentence.
            if (!refs.WasDiagnosed(dref))
                Identifier1(verb, written, "identifier-1 is a special register, which has no data description "
                    + $"entry: {SearchOccursQuote} ({SearchIdentifier1Rule("SR2")})");
            return null;
        }
        var table = operand.Item;

        // SR2, first sentence — the OCCURS clause and its INDEXED phrase. Reported FIRST and alone: SR2's second
        // sentence and SR3 are both about "the level for which the SEARCH is applicable", which a non-table has
        // not got, so screening them against one would name a level that does not exist.
        if (!table.IsTable && data.Edition.NoteCauseReportedAtEntry(table.OccurrencesUndecidedBy)) return null;
        if (!table.IsTable)
        {
            Identifier1(verb, written, $"'{table.DisplayName}' is not a table — {SearchOccursQuote} "
                + $"({SearchIdentifier1Rule("SR2")})");
            return null;
        }
        if (table.IndexNames.Count == 0)
        {
            Identifier1(verb, written, $"the OCCURS clause of '{table.DisplayName}' has no INDEXED phrase — {SearchOccursQuote} "
                + $"({SearchIdentifier1Rule("SR2")}). The search varies the first index associated with identifier-1 "
                + $"({SearchVariesIndexRule}), so a table with no index cannot be searched; add INDEXED BY to the OCCURS clause.");
            return null;
        }

        // SR1 — the reference modifier. Not a shape this backend has not got round to: identifier-1 names a
        // TABLE, and a character slice of one is not a table.
        if (operand.IsReferenceModified)
            Identifier1(verb, written, data.Edition.Edition.Cite("\"identifier-1 must not be subscripted or reference modified\"",
                "\"Identifier-1 shall not be reference-modified\"",
                y2002: SearchNoSubscriptNoRefMod, y2014: SearchNoSubscriptNoRefMod)
                + $" ({SearchIdentifier1Rule("SR1")})");

        // SR2's second sentence — the ONLY written-form rule the subscript count can decide, and it is an UPPER
        // bound: a reference to a table item normally takes one subscript per OCCURS level (§2023:8.4.2.3), SR2
        // removes the SEARCHED level's, so more subscripts than identifier-1 has SUPERORDINATE tables means one
        // of them is at that level.
        //
        // ⛔ THERE IS NO LOWER BOUND, AND SR3 IS NOT ONE. "Identifier-1 may be contained within one or more other
        // tables, for which the subscripting is still required" reads like a demand on identifier-1's own written
        // form, and §2023:14.9.37.4 GR1 says in so many words that it is not: "The subscript that is used to determine
        // the occurrence of each superordinate table to search is specified by the user IN THE WHEN PHRASES.
        // Therefore, each appropriate subscript shall be set to the desired value before the SEARCH statement is
        // executed." The subscripting SR3 keeps required is required THERE — in the WHEN phrases, at run time —
        // not on identifier-1, so SR3 places no screen here at all; a lower bound enforced here REJECTS LEGAL
        // SOURCE. Measured, and this is how the mistake was caught: the CCVS suite writes the bare spelling
        // throughout — NC233A line 516 is `SEARCH ALL GRP2-ENTRY … WHEN SEC (IDX-1, IDX-2) = "(01,01)"` over
        // `02 GRP-ENTRY OCCURS 10 … 03 GRP2-ENTRY OCCURS 10`, the outer occurrence coming from IDX-1 in the WHEN
        // exactly as GR1 describes — and a lower bound failed six NIST programs (NC231A NC232A NC233A NC234A
        // NC237A NC238A) outright. Both spellings are legal: bare, and with the superordinate subscripts written
        // (which SR2 permits, banning only the searched level's). The second is a COBOL-2023 permission (§2002:14.8.34.2 SR1
        // and §2014:14.9.34.2 SR1 ban every subscript on identifier-1), gated on RECOGNITION by the parse arm of
        // VersionConformancePass (construct search-identifier-1-enclosing-subscript-2023), so this count
        // is the 2023 rule at every edition.
        // ⛔ THE ARITY WALK IS WRITTEN ONCE, IN DataItem (the drift test
        // SubscriptAdmissionDriftTests.TheSr3ArityWalk_IsWrittenExactlyOnce fails if a second copy appears).
        // SubscriptArity counts identifier-1 ITSELF plus every table ancestor, and the !IsTable arm above
        // has already returned, so the SUPERORDINATE count is exactly one less.
        int superordinate = table.SubscriptArity - 1;
        if (operand.SubscriptCount > superordinate)
        {
            Identifier1(verb, written, $"identifier-1 carries {operand.SubscriptCount} subscript"
                + $"{(operand.SubscriptCount == 1 ? "" : "s")} and '{table.DisplayName}' has "
                + (superordinate == 0 ? "no enclosing table"
                    : superordinate == 1 ? "1 enclosing table" : $"{superordinate} enclosing tables")
                + " — " + data.Edition.Edition.Cite("\"identifier-1 must not be subscripted or reference modified\"",
                    "\"identifier-1 shall not be subscripted at the level for which the SEARCH is applicable\"",
                    y2002: SearchNoSubscriptNoRefMod, y2014: SearchNoSubscriptNoRefMod)
                + $" ({SearchIdentifier1Rule("SR2")}). The search supplies that occurrence itself by varying the table's first "
                + $"index ({SearchVariesIndexRule}); "
                + (IdentifierOneMayWriteEnclosingSubscripts
                    ? "an enclosing table's occurrence may be written here or left to the WHEN phrases, which is where GR1 puts it."
                    : "an enclosing table's occurrence is left to the WHEN phrases, which is where GR1 puts it "
                      + "(COBOL-2023 first lets identifier-1 write it)."));
            // ⛔ A DYNAMIC-CAPACITY TABLE'S SCAN BOUND IS ITS ENCLOSING OCCURRENCE'S CAPACITY: with the
            // subscripts of identifier-1 unreadable there is no bound to bind, so this one cannot "continue" past its
            // report the way the fixed and occurs-depending tables do.
            if (table.IsDynamicTable) return null;
        }
        return operand;
    }

    /// <summary>⛔ A DYNAMIC-CAPACITY TABLE UNDER OTHER TABLES, SEARCHED WITH NO OCCURRENCE TO BOUND THE SCAN.
    /// The bound of a fixed table is its OCCURS integer and an occurs-depending table's is its data-name-1
    /// (outside the table, §2023:13.18.38.3 SR20): one value for every occurrence of the enclosing tables, which is why
    /// §2023:14.9.37.4 GR1 can leave those occurrences to the WHEN phrases. A dynamic-capacity table's bound is its CURRENT
    /// CAPACITY (§2023:8.5.1.9.1), and each occurrence of an enclosing table holds a capacity of its own, so the bound exists
    /// only for the occurrence the statement names — in identifier-1 (SR2 permits the enclosing subscripts there) or,
    /// as GR1 says, "in the WHEN phrases". Reported when neither names one: no WHEN condition references an element of
    /// the table, so the search can neither bound itself nor test anything about the table it varies.</summary>
    public void SearchNestedDynamicWithoutOccurrence(string verb, Core.DataReferenceContext dref, DataItem table)
    {
        using var atOperand = data.Edition.At(dref);
        Identifier1(verb, WrittenSource.Of(dref), $"'{table.DisplayName}' is a dynamic-capacity table inside "
            + $"{table.SubscriptArity - 1} enclosing table{(table.SubscriptArity == 2 ? "" : "s")}, so the search is "
            + $"bounded by the current capacity of ONE occurrence's table ({data.Edition.Edition.CiteFrom2014("§2014:8.5.1.6.3", "§2023:8.5.1.9.1")}: \"The number of occurrences "
            + "allocated at a particular time is referred to as the current capacity of the table\"), and neither "
            + "identifier-1 nor any WHEN phrase subscripts it: \"The subscript that is used to determine the "
            + "occurrence of each superordinate table to search is specified by the user in the WHEN phrases\" "
            + $"({data.Edition.Edition.CiteRule("§2014:14.9.34.3 GR1", "§2023:14.9.37.4 GR1", y2002: "§2002:14.8.34.3 GR1", y2014: "§2014:14.9.34.3 GR1")}). "
            + (IdentifierOneMayWriteEnclosingSubscripts ? "Write the enclosing subscripts on identifier-1, or reference" : "Reference")
            + $" an element of '{table.DisplayName}' in a WHEN phrase"
            + (IdentifierOneMayWriteEnclosingSubscripts ? "." : " (COBOL-2023 first lets identifier-1 write the enclosing subscripts)."));
    }

    /// <summary>Whether the edition under compile lets identifier-1 of SEARCH carry its enclosing tables' subscripts
    /// (ISO §2023:14.9.37.3 SR2, a COBOL-2023 permission). The ONE reading is the construct row the parse arm of
    /// VersionConformancePass gates on, so the advice in the SR2 and dynamic-capacity-table messages can never name an edge the gate does not.</summary>
    private bool IdentifierOneMayWriteEnclosingSubscripts =>
        ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.SearchIdentifier1EnclosingSubscript2023);

    /// <summary>The citation of SEARCH's identifier-1 rule in the edition in force (kb/Work PB4950): COBOL-85 states all of it, the
    /// OCCURS clause with an INDEXED BY phrase and the absence of a subscript and a reference modifier, in one syntax rule
    /// (§1985:VI.6.22.3 SR1); COBOL-2002 and later split it over SR1 to SR3.</summary>
    private string SearchIdentifier1Rule(string sr2023) =>
        data.Edition.Edition.CiteRule("§1985:VI.6.22.3 SR1", "§2023:14.9.37.3 " + sr2023,
            y2002: "§2002:14.8.34.2 SR1", y2014: "§2014:14.9.34.2 SR1");

    /// <summary>The words of the OCCURS-with-INDEXED requirement of identifier-1, in the edition's own text.</summary>
    private string SearchOccursQuote => data.Edition.Edition.Cite(
        "\"its description must contain an OCCURS clause including an INDEXED BY phrase\"",
        "\"the data description of identifier-1 shall contain an OCCURS clause with an INDEXED phrase\"",
        y2002: SearchOccursQuote2002, y2014: SearchOccursQuote2002);

    /// <summary>The words of SR1 of §2002:14.8.34.2 and of §2014:14.9.34.2 that ban a subscript and a reference modifier on identifier-1.</summary>
    private const string SearchNoSubscriptNoRefMod = "\"Identifier-1 shall not be subscripted or reference modified\"";

    /// <summary>SR1 of §2002:14.8.34.2 and of §2014:14.9.34.2, which holds the OCCURS-with-INDEXED requirement beside the bans on a
    /// subscript and a reference modifier.</summary>
    private const string SearchOccursQuote2002 = "\"its data description entry shall contain an OCCURS clause including an INDEXED phrase\"";

    /// <summary>The rule that a SEARCH varies the first index of identifier-1's table, in the edition's own text.</summary>
    private string SearchVariesIndexRule => data.Edition.Edition.Cite("§1985:VI.6.22.4 GR2", "§2023:14.9.37.4 GR1",
        y2002: "§2002:14.8.34.3 GR1", y2014: "§2014:14.9.34.3 GR1");

    /// <summary>The identifier-1 sink (ISO §2023:14.9.37.3 SR1–SR3) — one code for one operand position, the same way
    /// COBOL1964–1966 group SR7–SR13 by the operand each is about.</summary>
    private bool Identifier1(string verb, string written, string message)
    {
        data.Edition.Error(DiagnosticCatalog.SearchIdentifier1Operand, $"{verb} {written}: {message}");
        return false;
    }

    /// <summary>ISO §2023:14.9.37.3 SR4, an ALL-FORMATS rule — "If the END-SEARCH phrase is specified, the NEXT SENTENCE
    /// phrase shall not be specified". Both formats call it with their WHEN arms, so the two cannot
    /// disagree. "The NEXT SENTENCE phrase" is the WHEN phrase's own brace alternative — an arm that IS NEXT
    /// SENTENCE (<see cref="StatementBinder.IsNextSentenceArm"/>, the ONE reading of that alternative); a NEXT
    /// SENTENCE inside an IF nested in a WHEN arm is the IF's phrase, not this statement's. Reported and the bind
    /// continues (§2023:4.2.2 ¶2 — the compile has failed, and one compile reports every violation it can see).</summary>
    /// <param name="verb">"SEARCH" or "SEARCH ALL", for the message.</param>
    /// <param name="endSearch">The END-SEARCH phrase, or null.</param>
    /// <param name="whenArms">The WHEN phrases' bodies, in source order.</param>
    public bool CheckSearchEndSearchNextSentence(string verb, ITerminalNode? endSearch,
                                                 IEnumerable<Core.StatementBlockContext> whenArms)
    {
        if (endSearch is null || !whenArms.Any(StatementBinder.IsNextSentenceArm)) return true;
        data.Edition.Error(DiagnosticCatalog.SearchEndSearchNextSentence,
            $"{verb}: the END-SEARCH phrase is specified and a WHEN phrase's body is NEXT SENTENCE — \"If the "
            + data.Edition.Edition.Cite("END-SEARCH phrase is specified, the NEXT SENTENCE phrase must not be specified\" (§1985:VI.6.22.3 SR5",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2023:14.9.37.3 SR4",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2002:14.8.34.2 SR2",
                "END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified\" (ISO §2014:14.9.34.2 SR2")
            + "). Write CONTINUE in that WHEN phrase, or remove END-SEARCH and end the sentence with a period.");
        return false;
    }

    // ── INSPECT (ISO §2023:14.9.22.3) — lifted at 10c ─────────────────────────────────────────────────────────────

    /// <summary>SR5 (§1985:VI.6.18.3 SR6 at --std 85) — a TALLYING counter shall be an elementary numeric data item, AS
    /// REFERENCED (<see cref="ItemCategory.IsElementaryNumericReference"/>): a reference-modified counter is class and category
    /// alphanumeric, so <c>N1 (1:2)</c> is refused here and never reaches the generated C# (a check of the
    /// base item's PICTURE would let it through, and Roslyn would refuse the program with CS1503).</summary>
    public bool CheckInspectTallyCounter(Place counter)
    {
        using var atOperand = data.Edition.On(counter);
        if (ItemCategory.IsElementaryNumericReference(counter)) return true;
        // A counter whose description was refused at its entry has no category to ask SR5 of: that refusal is the one
        // diagnostic, and the statement is not bound (kb/Work PB7383).
        if (counter.DenotedItem?.Pic is { IsRecovery: true }) return false;
        string why = counter is RefModPlace
            ? ": a reference-modified item is class and category alphanumeric ("
              + data.Edition.Edition.Cite("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6", "§2002:8.4.2.3.3 GR6", "§2014:8.4.2.3.3 GR6") + ")"
            : "";
        data.Edition.Error(DiagnosticCatalog.InspectOperandRule, $"INSPECT TALLYING counter '{counter.Item.DisplayName}' shall "
            + $"be an elementary numeric data item ({InspectRuleCitation("SR5", "SR6")}){why}");
        data.Procedure.WithdrawReceiver(counter);
        return false;
    }

    /// <summary>⛔ THE EDITION THAT MAKES INSPECT'S SIZE RULES SYNTAX RULES OVER DATA ITEMS. §1985:VI.6.18.3
    /// SR7, SR8 and SR9 say "the size of literal-3 or the data item referenced by identifier-5 must be equal to the size
    /// of literal-1 or the data item referenced by identifier-3" (and CHARACTERS and CONVERTING likewise), so at --std 85
    /// a mis-sized identifier is a program the standard does not allow. From 2002 the same words are general rules
    /// (§2023:14.9.22.4 GR14, GR15 and GR22) that SET EC-RANGE-INSPECT-SIZE at run time, so only literals are asked at
    /// compile time there. The one predicate, so the three rules read the same edition boundary.</summary>
    private bool InspectSizeRulesCoverDataItems => !DialectBehaviors.IsActive(DialectBehavior.InspectSizeRulesAreGeneralRules, data.Edition.DialectLevel);

    /// <summary>The rule's citation in the edition being compiled: the 2023 number, or the 1985 number at --std 85, where
    /// the REPLACING pair is SR7 and the CHARACTERS rule SR8 (CONVERTING's is SR9 in both).</summary>
    private string InspectRuleCitation(string rule2023, string rule1985) =>
        data.Edition.Edition.Cite($"§1985:VI.6.18.3 {rule1985}", $"§2023:14.9.22.3 {rule2023}",
            y2002: $"§2002:14.8.21.2 {rule2023}", y2014: $"§2014:14.9.21.2 {rule2023}");

    /// <summary>SR7 — with REPLACING CHARACTERS, literal-3 shall be ONE character (§1985:VI.6.18.3 SR8 at --std 85, which
    /// asks a data item's size too, being a syntax rule there; from 2002 an identifier-5 of another size is the
    /// run-time GR15 case — the runtime uses its first character, deterministic).</summary>
    public bool CheckInspectCharactersReplacement(BoundOperand rep)
    {
        using var atOperand = data.Edition.On(rep);
        var size = rep is BoundStringLiteral literal ? literal.Value.Length
            : InspectSizeRulesCoverDataItems && rep is BoundFieldOperand or BoundComputedOperand ? IntrinsicBinder.KnownWidth(rep)
            : null;
        if (size is null or 1) return true;
        data.Edition.Error(DiagnosticCatalog.InspectLiteralSize, $"INSPECT REPLACING CHARACTERS BY {InspectOperandImage(rep, size.Value, "literal-3", "identifier-5")} "
            + $"— the replacement shall be one character in length ({InspectRuleCitation("SR7", "SR8")})");
        return false;
    }

    /// <summary>⛔ ONE SIZE RULE FOR BOTH INSPECT OPERAND PAIRS. ISO §2023:14.9.22.3 SR6 ("When both
    /// literal-1 and literal-3 are specified, they shall be the same size except when literal-3 is a figurative
    /// constant") and SR9 ("When both literal-4 and literal-5 are specified they shall be the same size except when
    /// literal-5 is a figurative constant") are one rule over two pairs, so both pairs are asked here. Each operand
    /// arrives as the binder's <c>(Op, Figurative)</c> answer, and its size is <see cref="InspectOperandSize"/>'s:
    /// a figurative PATTERN (literal-1 / literal-4, a bare symbolic-character included) is the "implicit one character
    /// data item" of SR3, never skipped as "not a literal". Only a figurative REPLACEMENT is exempt, because GR14 /
    /// GR22 size it to the pattern at run time. An identifier on either side is no literal, so from 2002 the size check
    /// is GR14 / GR22's run-time EC-RANGE-INSPECT-SIZE; at --std 85 it is the syntax rule it is there
    /// (§1985:VI.6.18.3 SR7 and SR9), asked of the data item's static size.</summary>
    /// <param name="converting">False for a REPLACING pair (SR6; SR7 at --std 85), true for the CONVERTING pair (SR9).</param>
    public bool CheckInspectLiteralSizes((BoundOperand Op, bool Figurative) pattern,
        (BoundOperand Op, bool Figurative) replacement, bool converting)
    {
        using var atOperand = data.Edition.On(pattern.Op);
        if (replacement.Figurative || InspectOperandSize(pattern) is not { } patternSize
            || InspectOperandSize(replacement) is not { } replacementSize || patternSize == replacementSize) return true;
        // Each operand is named by what it IS: the standard's literal slot for a literal, its identifier slot
        // for a data item (§1985:VI.6.18.3 Formats 2 and 4: literal-1 / identifier-3 BY literal-3 / identifier-5;
        // literal-4 / identifier-6 TO literal-5 / identifier-7), never a data item called a literal.
        var (rule, phrase, patternSlots, replacementSlots) = converting
            ? (InspectRuleCitation("SR9", "SR9"), "CONVERTING", ("literal-4", "identifier-6"), ("literal-5", "identifier-7"))
            : (InspectRuleCitation("SR6", "SR7"), "REPLACING", ("literal-1", "identifier-3"), ("literal-3", "identifier-5"));
        data.Edition.Error(DiagnosticCatalog.InspectLiteralSize, $"INSPECT {phrase}: "
            + $"{InspectOperandImage(pattern.Op, patternSize, patternSlots.Item1, patternSlots.Item2)} "
            + $"and {InspectOperandImage(replacement.Op, replacementSize, replacementSlots.Item1, replacementSlots.Item2)} differ in size "
            + $"({rule} — the same size unless {replacementSlots.Item1} is a figurative constant)");
        return false;
    }

    /// <summary>§1985:VI.6.18.3 SR10 — "The same character must not appear more than once either in literal-4 or in the data
    /// item referenced by identifier-6". A syntax rule of the 1985 edition only: §2023:14.9.22.4 GR23
    /// ("the first occurrence of the character is used for replacement") replaces it, so from 2002 a repeated character
    /// is legal. Only literal-4 can be asked at compile time: the content of an identifier-6 is a run-time fact.</summary>
    public bool CheckInspectConvertingRepeatedCharacter(BoundOperand from)
    {
        using var atOperand = data.Edition.On(from);
        if (!InspectSizeRulesCoverDataItems || from is not BoundStringLiteral literal) return true;
        var seen = new HashSet<char>();
        foreach (var ch in literal.Value)
        {
            if (seen.Add(ch)) continue;
            data.Edition.Error(DiagnosticCatalog.InspectConvertingRepeatedCharacter, $"INSPECT CONVERTING literal-4 '{literal.Value}' "
                + $"holds the character '{ch}' more than once (§1985:VI.6.18.3 SR10)");
            return false;
        }
        return true;
    }

    /// <summary>The size of an INSPECT operand for the size rules: its literal size (<see cref="InspectLiteralSize"/>), or —
    /// where <see cref="InspectSizeRulesCoverDataItems"/> — a data item's static size (the ONE reader of an operand's
    /// compile-time width, <see cref="IntrinsicBinder.KnownWidth"/>: a reference modification with no length over an item of static
    /// size, and a function-identifier whose definition fixes its length, included); null when it is a run-time quantity.</summary>
    private int? InspectOperandSize((BoundOperand Op, bool Figurative) operand) =>
        InspectLiteralSize(operand)
        ?? (InspectSizeRulesCoverDataItems && operand.Op is BoundFieldOperand or BoundComputedOperand ? IntrinsicBinder.KnownWidth(operand.Op) : null);

    /// <summary>The statically known size of an INSPECT literal operand, for SR6 / SR9: a figurative constant is ONE
    /// character (ISO §2023:14.9.22.3 SR3: "If literal-1, literal-2, or literal-4 is a figurative constant, it refers to an
    /// implicit one character data item"), a nonnumeric literal its character count; null for an identifier, a
    /// function-identifier or an operand already refused, none of which is a literal.</summary>
    private static int? InspectLiteralSize((BoundOperand Op, bool Figurative) operand) =>
        operand.Op is BoundOperandError ? null
        : operand.Figurative ? 1
        : operand.Op is BoundStringLiteral literal ? literal.Value.Length
        : null;

    /// <summary>How a diagnostic names an INSPECT operand: its slot in the general format by what it is —
    /// <paramref name="literalSlot"/> for a literal or a figurative constant, <paramref name="identifierSlot"/> for a data
    /// item — then the operand itself.</summary>
    private static string InspectOperandImage(BoundOperand operand, int size, string literalSlot, string identifierSlot) =>
        operand switch
        {
            BoundStringLiteral literal => $"{literalSlot} '{literal.Value}' ({size} character{(size == 1 ? "" : "s")})",
            BoundFieldOperand field => $"{identifierSlot} (the data item '{field.Place.Item.DisplayName}', {size} character{(size == 1 ? "" : "s")})",
            BoundComputedOperand { Expr: BoundIntrinsicCall call } => $"{identifierSlot} (FUNCTION {call.Sig.Name}, {size} character{(size == 1 ? "" : "s")})",
            _ => $"{literalSlot} (a figurative constant, an implicit one-character item by SR3)",
        };

    /// <summary>⛔ THE ONE ELEMENTARY ARM OF INSPECT'S USAGE RULES. ISO §2023:14.9.22.3 SR1 and SR2 end in
    /// the same words — "an elementary item described implicitly or explicitly as usage display or national" — and
    /// SR2 is read as both its DISPLAY and its NATIONAL half, so a national identifier operand is admitted and no
    /// diagnostic quotes a rule that admits it. Both rules read this predicate; the usage half is the ONE
    /// "described implicitly or explicitly as usage display or national" predicate
    /// (<see cref="ItemCategory.IsDisplayOrNationalUsage"/>, which STRING SR1 asks too), so an item
    /// inside a GROUP-USAGE NATIONAL group answers its implicit usage.
    /// <para>⛔ IT IS ASKED OF THE REFERENCE, NOT OF ITS BASE ITEM: a reference-modified group
    /// (<c>G (1:2)</c>) is the elementary item reference modification creates (§1985:IV.4.3.8.4.4 GR5;
    /// <see cref="ItemCategory.IsElementaryReference"/>), of the base item's usage, and was refused COBOL0847 as the
    /// group its base is.</para></summary>
    internal static bool IsInspectElementaryCharacterItem(Place place) =>
        ItemCategory.IsElementaryOrBitNationalGroupReference(place) && ItemCategory.IsDisplayOrNationalUsage(place.Item);

    /// <summary>ISO §2023:14.9.22.3 SR1 — identifier-1 "shall reference either an alphanumeric or national group item or
    /// an elementary item described implicitly or explicitly as usage display or national": the group kinds by
    /// the ONE group classifier (a bit, strongly-typed or variable-length group is none of the two named), the
    /// elementary arm shared with SR2.</summary>
    internal static bool IsInspectIdentifier1(Place place) =>
        (ItemCategory.GroupKindsOf(place.Item) & (GroupKinds.Alphanumeric | GroupKinds.National)) != 0
        || IsInspectElementaryCharacterItem(place);

    /// <summary>SR2 — identifier-3 … identifier-n (every TALLYING / REPLACING / BEFORE / AFTER / CONVERTING
    /// identifier) shall reference an elementary item of usage display or national.</summary>
    public bool CheckInspectOperandUsage(Place p, string refText)
    {
        using var atOperand = data.Edition.On(p);
        if (IsInspectElementaryCharacterItem(p)) return true;
        data.Edition.Error(DiagnosticCatalog.InspectOperandRule, $"INSPECT operand '{refText}' shall reference an elementary item "
            + InspectOperandUsageWords + " " + InspectOperandUsageCitation);
        return false;
    }

    /// <summary>SR2's words for the usage: COBOL-85 has usage display alone ("described, implicitly or explicitly, as USAGE IS DISPLAY").</summary>
    private string InspectOperandUsageWords => data.Edition.Edition.Choose("described, implicitly or explicitly, as USAGE IS DISPLAY",
        "described implicitly or explicitly as usage display or national");

    /// <summary>What keeps a counter register out of a position that admits "an elementary item described implicitly or explicitly as usage display or
    /// national" (INSPECT SR1 and SR2, STRING SR1): the usage of the register's implicit description, PAGE-COUNTER's and LINE-COUNTER's binary integer
    /// (determination D-COUNTER-REGISTERS, docs/conformance/3). The usage is named from COBOL-2002, whose word BINARY-LONG is. Null for LINAGE-COUNTER, which is
    /// usage display, and for any other operand.</summary>
    internal static string? CounterOutsideDisplay(BoundOperand operand, EditionInfo edition) =>
        operand is BoundComputedOperand { Expr: var register } && AlgebraicRanges.CounterRegisterIsUsageDisplay(register) is false
            ? "is a counter register, an unsigned integer item of "
                + edition.Choose("a binary usage", $"USAGE {UsageFamilies.UsageWord(AlgebraicRanges.CounterRegisterUsage(register)!.Value)}")
                + ", which has no character image"
            : null;

    /// <summary>SR2's counter-register half (<see cref="CounterOutsideDisplay"/>).</summary>
    public bool CheckInspectCounterUsage(BoundOperand register, string refText)
    {
        using var atOperand = data.Edition.On(register);
        if (CounterOutsideDisplay(register, data.Edition.Edition) is not { } reason) return true;
        data.Edition.Error(DiagnosticCatalog.InspectOperandRule, $"INSPECT operand '{refText}' {reason}; it shall reference an elementary item "
            + InspectOperandUsageWords + " " + InspectOperandUsageCitation);
        return false;
    }

    /// <summary>SR2's function-identifier half: identifier-3 … identifier-n "shall reference an
    /// elementary item described implicitly or explicitly as usage display or national", and a function-identifier is
    /// described by its §2023:15.2 type, so a numeric, integer, index or boolean function (the folded FUNCTION LENGTH
    /// included) is refused beside the data item that is not display or national, through the ONE function
    /// reader (<see cref="IntrinsicArgumentRules.FunctionIsNotDisplayOrNational"/>) STRING SR1 asks.</summary>
    public bool CheckInspectFunctionUsage(BoundOperand function, string refText)
    {
        using var atOperand = data.Edition.On(function);
        if (!IntrinsicArgumentRules.FunctionIsNotDisplayOrNational(function, out var category)) return true;
        data.Edition.Error(DiagnosticCatalog.InspectOperandRule, $"INSPECT operand '{refText}' is {IntrinsicArgumentRules.FunctionUsageReason(category, data.Edition.Edition)}, "
            + "so it is not an elementary item " + InspectOperandUsageWords + " " + InspectOperandUsageCitation);
        return false;
    }

    /// <summary>The citation of the rule that an INSPECT operand reference an elementary item of usage display (or, from 2002,
    /// national): §1985:VI.6.18.3 SR2 ("must reference an elementary item described, implicitly or explicitly, as USAGE IS
    /// DISPLAY") at --std 85, §2023:14.9.22.3 SR2 from 2002 (kb/Work PB4950).</summary>
    private string InspectOperandUsageCitation => "(" + data.Edition.Edition.CiteRuleByChain("§2023:14.9.22.3 SR2", y2002: "§2002:14.8.21.2 SR2", y2014: "§2014:14.9.21.2 SR2") + ")";

    /// <summary>SR1's function-identifier half: identifier-1 "shall reference either an alphanumeric or
    /// national group item or an elementary item described implicitly or explicitly as usage display or national", and
    /// a Format 1 (TALLYING only) function-identifier is described by its §2023:15.2 type, so the numeric, integer, index
    /// and boolean ones are refused through the SAME reader as <see cref="CheckInspectFunctionUsage"/> (SR2).</summary>
    public bool CheckInspectIdentifier1FunctionUsage(BoundOperand function, string refText)
    {
        using var atOperand = data.Edition.On(function);
        if (!IntrinsicArgumentRules.FunctionIsNotDisplayOrNational(function, out var category)) return true;
        data.Edition.Error(DiagnosticCatalog.CharacterOperandUsage, $"INSPECT identifier-1 '{refText}' is {IntrinsicArgumentRules.FunctionUsageReason(category, data.Edition.Edition)}, "
            + "so it is not an elementary item described implicitly or explicitly as "
            + data.Edition.Edition.Cite("USAGE IS DISPLAY (§1985:VI.6.18.3 SR1)", "usage display or national (ISO §2023:14.9.22.3 SR1)",
                "usage display or national (ISO §2002:14.8.21.2 SR1)", "usage display or national (ISO §2014:14.9.21.2 SR1)"));
        return false;
    }

    // ── The … INTO phrase's OWN syntax rules (READ §2023:14.9.30.3 · RETURN §2023:14.9.34.3) ───────────────────────────

    /// <summary>
    /// ⛔ <b>THE ONE ADMISSIBILITY SCREEN FOR AN <c>… INTO</c> RECEIVER</b> — READ (ISO §2023:14.9.30.3 SR1 and SR2)
    /// and RETURN (§2023:14.9.34.3 SR2 and SR3), four syntax rules over two verbs, reached from the ONE place all
    /// three INTO arms funnel through (<c>MoveBinder.BindIntoPhrase</c>), so the next INTO-bearing verb inherits
    /// the rule by construction rather than by an edit.
    ///
    /// <para><b>What it enforces.</b> (1) The admissibility pair, which is the whole of the rule: the phrase is
    /// admitted when the description entry has at most one record description (arm a), OR when identifier-1 AND
    /// EVERY record-name of the file <i>"describe an alphanumeric group item or an elementary item of category
    /// alphanumeric or category national"</i> (arm b). (2) The strongly-typed receiver's record-area COUNT.
    /// Both rules' wording, and the one place they differ, ride <see cref="IntoPhraseRules"/>.</para>
    ///
    /// <para><b>Why arm b) is worded over ALL the record-names.</b> Several record descriptions share ONE record
    /// area (§2023:13.4.2), and the phrase moves <i>the record area</i> (§2023:14.9.30.4 GR4b). Which description the area
    /// currently holds is a run-time fact, so the only way the move's category can be known at compile time is
    /// for every description — and the receiver — to be a shape a group move copies without conversion.</para>
    ///
    /// <para><b>What this screen deliberately does NOT check.</b> The second sentence of §2023:14.9.30.3 SR2 /
    /// §2023:14.9.34.3 SR3 (<i>"shall be a strongly-typed group item of the same type as identifier-1"</i>) is the same
    /// predicate over the same pair that §2023:14.9.25.3 SR2 already applies to this move's SENDER — which IS the
    /// record area — and <c>MoveTable16.Validity</c> refuses it under SR2 and <c>MoveBinder</c> reports it as COBOL1533, naming the phrase. A second
    /// copy here is one rule in two places, this repository's most reproducible defect. The COUNT obligation is
    /// checked here because nothing else can express it: with several record areas the MOVE screen inspects only
    /// <c>FileModel.AreaRecord</c>, so a file whose LARGEST record happens to be the right type passed
    /// everything (probe 5). READ's sentence says "if specified", so an FD with no record description entry meets the
    /// rule, and the MOVE screen leaves its implied record (<c>DataItem.IsImpliedRecord</c>) out.</para>
    ///
    /// <para><b>No edition gate, and none is needed</b> (feedback_four_editions_one_compiler — the question was
    /// asked, not skipped). The admissibility rule is an all-editions rule, present since COBOL-85. The two
    /// shapes that make the 2023 wording NARROWER than its '85 ancestor — <i>alphanumeric</i> group item rather
    /// than any group item, and category <i>national</i> — cannot be DECLARED below the edition that introduced
    /// them (TYPEDEF/TYPE and USAGE NATIONAL are COBOL-2002, DYNAMIC LENGTH is COBOL-2014), so one predicate is
    /// per-edition-correct by construction rather than by a gate that could drift. §2023:13.4.5.3 SR3's record-less FD
    /// needs no arm of its own in the count: the binder materializes the implied record area (FILES design D18), so arm a)
    /// answers the same at every edition.</para>
    /// </summary>
    /// <param name="file">The file whose record area is the phrase's sender.</param>
    /// <param name="receiver">identifier-1, as resolved.</param>
    /// <param name="rules">The verb's own rules row.</param>
    /// <returns>true when the phrase conforms; false after reporting.</returns>
    public bool CheckIntoReceiver(FileModel file, Place receiver, IntoPhraseRules rules)
    {
        using var atOperand = data.Edition.On(receiver);
        CheckPhraseOperandIsNotRecordArea(file, receiver, rules.AreaVerb, rules.Statement);
        int count = file.Records.Count;
        // Arm a) of the admissibility rule and the strong-receiver rule impose THE SAME condition, which is why
        // one predicate answers both: READ's read "no record description entry or only one" and "at most one
        // record area" (count ≤ 1); RETURN's read "only one" and "exactly one" (count = 1).
        bool admittedByCount = rules.AdmitsRecordCount(count);

        // ── §2023:14.9.30.3 SR2 / §2023:14.9.34.3 SR3, the COUNT obligation. A strongly-typed identifier-1 is unreachable
        //    below COBOL-2002 (the TYPE clause's edition), so this arm needs no gate of its own.
        //    The receiver's PLACE KIND is deliberately not filtered the way arm b) filters it below: a
        //    reference-modified or RENAMES view of a strongly-typed group — which §2023:8.4.3.3.4 GR6 would make an
        //    elementary alphanumeric item, outside this rule's reach — cannot BE written. Measured, not assumed:
        //    `READ f INTO WS-STRONG(1:4)` draws COBOL1647 (§2023:8.4.3.3.3 SR1, reference modification of a
        //    strongly-typed group item) and a RENAMES over one draws COBOL1532 (§2023:13.18.57.3 SR4), both before
        //    this screen runs. A guard for a shape nothing can reach is a guard nothing can contradict. ──
        if (StrongTypeModel.IsStrongGroup(receiver.Item))
        {
            // ⛔ THE ADMISSIBILITY RULE IS NOT ALSO REPORTED FOR A STRONG RECEIVER, and that is a derivation, not
            // a preference: §2023:13.18.29.4 GR3 excludes a strongly-typed group from the alphanumeric group items, so
            // arm b) can NEVER admit one, leaving arm a) — which is the condition just tested. For this receiver
            // the two rules say the same thing and SR2/SR3 is the one that names the reason; emitting both is
            // emitting one fact twice.
            if (admittedByCount) return true;
            data.Edition.Error(DiagnosticCatalog.IntoPhraseStrongReceiverRecordAreas,
                $"{rules.Statement} '{ReceiverFace(receiver)}': identifier-1 is a strongly-typed group item, so "
                + $"{rules.StrongReceiverCount} ({rules.StrongReceiverCite}) — {EntryFace(file, rules, count)}. The record descriptions "
                + "share one record area, so which type the area holds is not decidable from the statement.");
            return false;
        }

        // ── §2023:14.9.30.3 SR1 / §2023:14.9.34.3 SR2, arm a) then arm b). ──
        if (admittedByCount) return true;
        // BOTH halves of arm b), and the FIRST offender of each is kept so the message names WHICH item failed
        // rather than restating the rule. identifier-1 is reported in preference to a record: it is the operand
        // the programmer chose, and a record-name they may not have written.
        DataItem? badRecord = file.Records.FirstOrDefault(r => !AdmitsIntoRecord(r, data.Edition.Edition));
        bool badReceiver = !AdmitsIntoOperand(receiver, data.Edition.Edition);
        if (badRecord is null && !badReceiver) return true;

        string why = badReceiver
            ? $"identifier-1 '{ReceiverFace(receiver)}' is {ItemCategory.Face(receiver.Item, data.Edition.Edition)}"
            : $"the record '{badRecord!.DisplayName}' is {ItemCategory.Face(badRecord, data.Edition.Edition)}";
        // The rule as the edition being compiled numbers and words it: a general rule of the file's I-O module at
        // COBOL-85, the 2023 syntax rule from 2002.
        int level = data.Edition.DialectLevel;
        data.Edition.Error(DiagnosticCatalog.IntoPhraseReceiverNotAdmissible,
            $"{rules.Statement} '{ReceiverFace(receiver)}': {rules.Admissibility.At(level, file.Organization)} admits the phrase on two "
            + $"grounds and neither holds — a) {rules.AdmissibilityArmA.At(level, file.Organization)}, but {EntryFace(file, rules, count)}; "
            + $"or b) identifier-1 and ALL record-names associated with file-name-1 {rules.AdmissibilityArmB.At(level, file.Organization)}, "
            + $"but {why}. Write the statement without the INTO phrase and MOVE from the record-name you mean.");
        return false;
    }

    /// <summary>Arm b) applied to identifier-1. A level-66 THROUGH alias is "an alphanumeric group item" by
    /// §2023:13.18.45.4 GR2 — the FIRST alternative arm b) admits, not the elementary one — and is admitted without
    /// reading the entry behind it; the alias is a group item, NOT a composed elementary view (the same
    /// reading <c>MoveTable16.OperandItem</c> takes of the alias for SR9). A REFERENCE-MODIFIED receiver
    /// is read through its VIEW's category, the ONE reader <see cref="ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)"/>:
    /// §2023:8.4.3.3.4 GR6 gives the unique data item "the same class, category, and usage as
    /// that defined for" identifier-1 and §1985:IV.4.3.8.4.4 GR5 "the same class and category as that defined for" it (the
    /// 1985 rule has no usage to keep: it has no national usage), and each rewrites only the edited and numeric categories
    /// to alphanumeric (from 2002, national under a national usage; GR6 c), so <c>READ F INTO WS-NUM(1:4)</c> is admitted while
    /// <c>READ F INTO WS-ALPHA(1:4)</c> over a category-alphabetic item draws the refusal its unsliced twin draws.
    /// A blanket "every reference-modified place is alphanumeric" admitted the alphabetic slice.</summary>
    private static bool AdmitsIntoOperand(Place p, EditionInfo edition) =>
        p is RenamesPlace || ItemCategory.IsAlphanumericOrNational(p, edition);

    /// <summary>Arm b) applied to ONE record-name — "an alphanumeric group item or an elementary item of category
    /// alphanumeric or category national", which is exactly <see cref="ItemCategory.IsAlphanumericOrNational"/>:
    /// its group arm IS §2023:13.18.29.4 GR3's alphanumeric group item and its national arm covers both the elementary
    /// national item and the GR2 b) national group. Never a second category walk.</summary>
    private static bool AdmitsIntoRecord(DataItem item, EditionInfo edition) => ItemCategory.IsAlphanumericOrNational(item, edition);

    /// <summary>How identifier-1 names itself in these two diagnostics.</summary>
    private static string ReceiverFace(Place p) => p.Item.DisplayName;

    /// <summary>How the description entry names itself in these two diagnostics. A method rather than a local,
    /// so the string is built on the DIAGNOSTIC path only — <see cref="CheckIntoReceiver"/> runs on every INTO
    /// phrase in the source element and almost all of them conform.</summary>
    private static string EntryFace(FileModel file, IntoPhraseRules rules, int count) =>
        $"this {rules.EntryFace} for '{file.DisplayName}' has {count}";

    // ── Arithmetic composite of operands (ISO §2023:14.7.7 SR2) — lifted at 10e ──────────────────────────────────

    /// <summary>The per-edition COMPOSITE-OF-OPERANDS check (ISO §2023:14.7.7 SR2, NATIVE arithmetic, the four
    /// arithmetic statements ONLY — COMPUTE expressions are explicitly exempt, §2023:8.8.1.2 GR7): the hypothetical item
    /// superimposing the statement's fixed-point operands aligned on their decimal points shall not exceed the
    /// edition's digit cap (18 at COBOL-85, §1985:VI.6.4.4 SR2; 31 from 2002). Float/binary-native operands are excluded
    /// (rule 2b — the composite is then over the remaining operands).</summary>
    public bool CheckComposite(string verb, IEnumerable<BoundExpr> operands, IEnumerable<Receiver> receivers,
        CompositeMembers members = CompositeMembers.AllOperands)
    {
        if (data.Procedure.InForce(data.State.Configuration.Options).Arithmetic != ArithmeticMode.Native) return true;   // §2023:14.7.7 SR2 applies only where native arithmetic is in force for the statement (§2002:8.8.1.3)
        int maxInt = 0, maxFrac = 0;
        bool leftOut = false;   // rule 2 b)'s premise: an operand of a kind it leaves out of the composite is written
        void Shape(int digits, int scale)
        {
            maxInt = Math.Max(maxInt, digits - scale);   // a negative (P-scaled) scale ADDS integer positions
            maxFrac = Math.Max(maxFrac, Math.Max(0, scale));
        }
        // ISO §2023:14.7.7 rule 2b: a data item of usage binary-char/-short/-long/-double is EXCLUDED from the composite
        // (the composite is then over the OTHER operands, still capped at 31) — like a floating-point operand. Those
        // four picture-less usages carry Category Numeric + IsFloat false, so without this guard they were wrongly
        // superimposed (BINARY-DOUBLE contributes up to 20 integer digits) and pushed a conforming program past 31
        // (COBOL0805). COMP-5 is NOT in rule 2b's list and stays counted; float usages are already IsFloat. (CA6.)
        // Category NUMERIC-EDITED is IN the composite: a MULTIPLY/DIVIDE GIVING resultant is a
        // composite member (§2023:14.9.26.3 SR4 counts ALL operands; §2023:14.9.12.3 SR4 excludes only REMAINDER) and
        // §2023:14.9.26.3/§2023:14.9.12.3 SR2 admit it as numeric-edited — requiring Category Numeric silently dropped it.
        // A floating-point-FORM edited mask (IsFloatEdited) is excluded as a DOCUMENTED READING, not rule 2b's
        // text (its list names usages and float literals, never an edited form): the composite is a
        // superimposition "aligned on their decimal points" (§2023:14.7.7 SR2's own definition) and an E-form mask
        // has no fixed decimal point to align — the same property that puts every listed exclusion outside
        // the superimposition. Its DigitPositions is 0 anyway, so inclusion would contribute nothing.
        static bool InComposite(PicInfo p) =>
            p is { Category: PicCategory.Numeric or PicCategory.NumericEdited, IsFloat: false, IsFloatEdited: false }
            && !UsageFamilies.IsFixedWidthBinary(p.Usage);
        static bool LeftOutByUsage(PicInfo p) => p.IsFloat || UsageFamilies.IsFixedWidthBinary(p.Usage);
        void OfExpr(BoundExpr e)
        {
            switch (e)
            {
                case BoundIntrinsicCall: leftOut = true; break;
                case BoundNumRef { Place.Item.Pic: { } p } when InComposite(p):
                    var (d, s) = ValueLiteralScreen.StoredShapeOf(p);   // the ONE fixed-point geometry (edited: mask-derived)
                    Shape(d, s);
                    break;
                case BoundNumRef { Place.Item.Pic: { } p } when LeftOutByUsage(p): leftOut = true; break;
                // §2023:14.7.7 rule 2a/2b: a FLOATING-POINT literal is excluded from the composite — counting the
                // E-form's characters here rejected legal `ADD 1.5E+3 TO <PIC 9(28)>`. The exclusion is
                // COBOL-2014's (§2014:14.7.6 rule 2, a floating-point literal among the operands rule 2b leaves out; the
                // 2014 Annex lists it as the change from the previous standard): §2002:14.6.6 SR2 excludes only intrinsic
                // functions and the binary and floating-point usages, so at COBOL-2002 a floating-point literal counts.
                // ⛔ AT ITS VALUE'S POSITIONS: the operands are superimposed "aligned on their decimal points", and the literal's value is
                // its significand times the power of ten (§2002:8.3.1.2.2.2 rule 5), so the exponent moves the point: 1.0E-100 has
                // 101 fraction positions, and a 31-digit significand times 10 ** 30 is a 31-digit integer.
                case BoundNumLiteral lit when !data.Edition.Edition.CompositeLeavesOutFloatingLiterals
                                              || !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(lit.Text):
                    // The significand's written digits, and their scale moved by the exponent, from the one numeric-literal split.
                    // A bound numeric literal's text is canonical (LiteralOperandBinder.CheckLiteral, the folds' FormatFunctionText),
                    // so one that does not split is a binder defect, reported here rather than left out of the composite.
                    if (!WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(lit.Text, out var parts))
                        throw new InvalidOperationException($"bound numeric literal '{lit.Text}' is not a canonical numeric literal");
                    int exponent = 0;
                    if (parts.IsFloating && !parts.TryExponent(out exponent)) break;   // a literal its own form rule refused
                    Shape(parts.Digits.Length, parts.Scale - exponent);
                    break;
                case BoundNumLiteral: leftOut = true; break;   // a floating-point literal, from COBOL-2014
            }
        }
        bool receiversOnly = members is CompositeMembers.ReceivingItems85 && data.Edition.Edition.CompositeOfProductIsOfReceivers;
        if (!receiversOnly) foreach (var e in operands) OfExpr(e);
        foreach (var r in receivers)
            if (r.Place.Item.Pic is { } rp)
            {
                if (LeftOutByUsage(rp)) leftOut = true;
                if (!InComposite(rp)) continue;
                var (rd, rs) = ValueLiteralScreen.StoredShapeOf(rp);
                Shape(rd, rs);
            }

        // The cap is the edition's digit capacity: 31 from COBOL-2002 (§2023:14.7.7 SR2a) and 18 at COBOL-85
        // (§1985:VI.6.4.4 SR2: "must not contain more than 18 decimal digits"). The earlier "31 at every edition"
        // rested on CCVS-85 NC101A (MULTIPLY 9(3)V9(3) BY 9(18)), but at 85 that composite is its one receiver, 18
        // digits (§1985:VI.6.20.3 SR3), so the program conforms to the 18-digit cap.
        int composite = maxInt + maxFrac;
        int cap = data.Edition.MaxDigits;
        if (composite <= cap) return true;
        data.Edition.Error(DiagnosticCatalog.ArithmeticCompositeTooWide,
            $"{verb}: the composite of operands spans {composite} digits ({maxInt} integer + {maxFrac} fraction); "
            + (leftOut
                ? data.Edition.Edition.Cite(
                    "ISO/IEC 1989:1985 caps the composite of operands at 18 digits (§1985:VI.6.4.4 SR2)",
                    "where an operand is an intrinsic function, a floating-point literal or an item of a binary or floating-point "
                    + "usage, ISO/IEC 1989 caps the composite of all other operands at 31 digits (§2023:14.7.7 rule 2 b))",
                    "where an operand is an intrinsic function or an item of a binary or floating-point usage, ISO/IEC 1989 caps "
                    + "the composite of the other operands at 31 digits (§2002:14.6.6 rule 2 b))",
                    "where an operand is an intrinsic function, a floating-point literal or an item of a binary or floating-point "
                    + "usage, ISO/IEC 1989 caps the composite of all other operands at 31 digits (§2014:14.7.6 rule 2 b))")
                : data.Edition.Edition.Cite(
                    "ISO/IEC 1989:1985 caps the composite of operands at 18 digits (§1985:VI.6.4.4 SR2)",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2023:14.7.7 rule 2 a))",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2002:14.6.6 rule 2 a))",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2014:14.7.6 rule 2 a))")));
        return false;
    }

    // ── INITIALIZE (ISO §2023:14.9.20.3) — lifted at 10e ──────────────────────────────────────────────────────────

    /// <summary>§2023:14.9.20.3 SR6 ("the same category shall not be repeated in a REPLACING phrase") AND §2023:5.2.6.4
    /// ("any single alternative shall be specified only once") — ONE check, because a category-name is a SET of
    /// category words and the two rules are the same ban at two scopes: SR6 across the phrase's items, §2023:5.2.6.4
    /// within one item's category-name. <paramref name="namedSoFar"/> is the caller's running union.</summary>
    public bool CheckInitializeCategoryUnique(InitializeCategorySet namedSoFar, InitializeCategory cat)
    {
        if (!namedSoFar.Contains(cat)) return true;
        data.Edition.Error(DiagnosticCatalog.InitializeCategoryRepeated,
            $"INITIALIZE REPLACING repeats the category-name {InitializeCategories.Spelling(cat)} "
            + data.Edition.Edition.Cite(
                "(§1985:VI.6.17.3 SR3 — \"The same category cannot be repeated in a REPLACING phrase\")",
                "(ISO §2023:14.9.20.3 SR6 — each category at most once in the phrase; §2023:5.2.6.4 — each alternative at "
                + "most once within one category-name)",
                "(ISO §2002:14.8.19.2 SR5 — each category at most once in the phrase; §2002:5.1.5.3 — each alternative at "
                + "most once within one category-name)",
                "(ISO §2014:14.9.19.2 SR5 — each category at most once in the phrase; §2014:5.2.5.3 — each alternative at "
                + "most once within one category-name)"));
        return false;
    }

    /// <summary>ISO §2023:14.9.20.2 + §2023:5.2.6.3 — the VALUE phrase's <c>{ ALL | category-name }</c> is a BRACE, and
    /// "one of the alternatives contained within the braces shall be explicitly specified or is implicitly
    /// selected": neither is implicitly selected here, so a bare <c>TO VALUE</c> is not conforming source: the clause
    /// carries no "note 2" that admits it. The binder recovers as ALL after this diagnostic, so one statement yields one message.</summary>
    public void CheckInitializeValueChoicePresent() =>
        data.Edition.Error(DiagnosticCatalog.InitializeValueChoiceMissing,
            "INITIALIZE TO VALUE requires ALL or a category-name before VALUE ("
            // The VALUE phrase is COBOL-2002's: COBOL-85 names the edition that introduced it (P2.3a(a)).
            + data.Edition.Edition.CiteFrom2002("ISO §2002:14.8.19.1 — the braced choice is mandatory, §2002:5.1.5.2",
                "ISO §2023:14.9.20.2 — the braced choice is mandatory, §2023:5.2.6.3",
                "ISO §2014:14.9.19.1 — the braced choice is mandatory, §2014:5.2.5.2")
            + ")");

    /// <summary>ISO §2023:14.9.20.3 SR3 — "for each DATA-POINTER, FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or
    /// PROGRAM-POINTER phrase specified as the category-name in the REPLACING phrase, identifier-2 shall be
    /// specified". literal-1 is what the rule excludes, because §2023:14.9.20.4 GR4 makes the implicit statement a SET
    /// for exactly those five categories and no SET format (§2023:14.9.39) admits a literal sending operand.</summary>
    public void CheckInitializeReplacingSetCategoryIdentifier(InitializeCategorySet cats, string literalText)
    {
        foreach (var cat in InitializeCategories.All)
            if (cats.Contains(cat) && InitializeCategories.IsSetForm(cat))
            {
                data.Edition.Error(DiagnosticCatalog.InitializeReplacingPointerNeedsIdentifier,
                    $"INITIALIZE REPLACING {InitializeCategories.Spelling(cat)} DATA BY the literal {literalText}: "
                    + $"identifier-2 shall be specified ({data.Edition.Edition.CiteRuleFrom2002("§2002:14.8.19.2 SR2", "§2023:14.9.20.3 SR3", y2014: "§2014:14.9.19.2 SR2")} — the implicit statement for this "
                    + $"category is a SET, {data.Edition.Edition.CiteFrom2002("§2002:14.8.19.3 GR4", "§2023:14.9.20.4 GR4", y2014: "§2014:14.9.19.3 GR4")}, and no SET format admits a literal sending operand)");
                return;   // one message per REPLACING item, naming the first offending category
            }
    }

    /// <summary>ISO §2023:14.9.20.3 SR4 for the SET-form categories — "a SET statement with identifier-2 as the sending
    /// operand and an item of the specified category as the receiving operand shall be valid". §2023:14.9.39's pointer
    /// and object-reference formats admit only a sending operand of the receiver's own category, so category
    /// agreement is the necessary condition; an object-reference pair's §2023:9.3.8.2 class conformance is the OO
    /// lane's rule and is not re-stated here.</summary>
    public void CheckInitializeReplacingSetCategoryAgrees(
        InitializeCategory cat, InitializeCategory? senderCat, string senderText)
    {
        string spelled = InitializeCategories.Spelling(cat);
        data.Edition.Error(DiagnosticCatalog.InitializeReplacingSetCategoryMismatch,
            $"INITIALIZE REPLACING {spelled} DATA BY {senderText}, which is "
            + (senderCat is { } sc ? $"an item of category {InitializeCategories.Spelling(sc)}" : "not a data item")
            + $": {data.Edition.Edition.CiteRuleFrom2002("§2002:14.8.19.2 SR3", "§2023:14.9.20.3 SR4", y2014: "§2014:14.9.19.2 SR3")} requires that `SET <a {spelled} item> TO identifier-2` be valid, and "
            + $"{data.Edition.Edition.CiteFrom2002("§2002:14.8.35", "§2023:14.9.39", y2014: "§2014:14.9.35")} admits only a sending operand of the receiver's own category");
    }

    /// <summary>ISO §2023:14.9.20.3 SR5 — "The data description entry for the data item referenced by identifier-1
    /// shall not contain a RENAMES clause" (a level-66 entry).
    /// <para>⛔ IT TAKES THE <b>RESOLVED</b> ITEM, not the candidate list a NAME
    /// lookup returns: a level-66 entry resolves perfectly well, so it never reaches the arm where the reference does NOT
    /// resolve. Asking the resolved item is also what makes the rule
    /// QUALIFICATION-correct: `INITIALIZE R66 IN REC-2` names one entry, and a name lookup that returns every
    /// same-named candidate answers about the wrong one as readily as the right one.</para>
    /// <para>⛔ AND IT ASKS THE ENTRY THE NAME DENOTES, NOT THE ONE WHOSE STORAGE IS USED. The
    /// non-THROUGH alias resolves to data-name-2's own place (§2023:13.18.45.4 GR1), whose <see cref="Place.Item"/> is
    /// data-name-2 — so `INITIALIZE GALIAS` over `66 GALIAS RENAMES SG` compiled and initialized SG, measured,
    /// while its THROUGH sibling was refused. <see cref="Place.DenotedItem"/> answers the level-66 entry for both
    /// forms; a reference-modified operand (whose DenotedItem is null — there is no declared item) is asked
    /// through its inner reference, as before.</para></summary>
    public bool CheckInitializeTargetRenames(string refText, Place place)
    {
        using var atOperand = data.Edition.On(place);
        if (place.NamedItem.Renames is null) return true;   // the entry the name denotes, under any decoration (Place.NamedItem)
        data.Edition.Error(DiagnosticCatalog.InitializeRenamesItem,
            $"INITIALIZE '{refText}' — the data description entry for identifier-1 shall not contain a RENAMES "
            + "clause (" + data.Edition.Edition.CiteRuleByChain("§2023:14.9.20.3 SR5", y2002: "§2002:14.8.19.2 SR4", y2014: "§2014:14.9.19.2 SR4") + ")");
        return false;
    }

    // ── Sequential file I/O (ISO §2023:14.9.27 / §2023:14.9.51) — lifted at 10h ───────────────────────────────────────

    /// <summary>§2023:13.4.6.3 SR3/SR4 — a sort-merge (SD) file-name may be referenced ONLY by SORT / MERGE /
    /// RELEASE / RETURN (and a SORT/MERGE USING/GIVING). Every other input-output statement rejects at BIND
    /// time, so no statement (CLOSE / DELETE / DELETE FILE included) runs against an UNREGISTERED connector, where the
    /// fail-open registry would report the SUCCESSFUL '00'. <paramref name="verbRule"/> is the verb's OWN restatement of the rule
    /// where its clause carries one (UNLOCK: §2023:14.9.47.3 SR1, "File-name-1 shall not refer to a sort file or a
    /// merge file."), named beside §2023:13.4.6.3 so the message cites both. Returns the message (for the caller's
    /// BoundUnsupported placeholder), or null for a non-SD file.</summary>
    public string? ScreenSortMergeFile(FileModel file, string verb, string? verbRule = null)
    {
        if (!file.IsSortMerge) return null;
        string msg = $"{verb} may not name the sort-merge file '{file.DisplayName}' — an SD file-name may "
            + "appear only in SORT/MERGE/RELEASE/RETURN ("
            + data.Edition.Edition.CiteRule("§1985:XI.3.2.3 SR3", "§2023:13.4.6.3 SR3/SR4", y2002: "§2002:13.3.5.2 SR3/SR4", y2014: "§2014:13.4.5.2 SR3/SR4")
            + (verbRule is null ? ")" : $"; {verbRule})");
        data.Edition.Error(DiagnosticCatalog.SortMergeFileInIoStatement, msg);
        return msg;
    }

    /// <summary>⛔ THE ONE §2023:13.4.6.3 SR4 SCREEN, ASKED OF EVERY INPUT-OUTPUT STATEMENT'S OWN OPERANDS —
    /// <i>"A record description entry associated with file-name-1 shall not be specified in an
    /// input-output statement other than following the word FROM or the word INTO."</i> The input-output statements
    /// are the edition's own set (<see cref="InputOutputStatementForms"/>): from 2002 the eight statements
    /// §2023:9.1.13.1 names as those whose execution sets the I-O status — CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK
    /// and WRITE — and the statement binder calls this for every statement from its ONE funnel, so a new operand position in
    /// any of them is screened by construction.
    /// <para>It is asked at every operand position, not only the WRITE / REWRITE record-name slot (<see cref="ScreenSortMergeFile"/> on
    /// the record's file); an SD record anywhere else — <c>WRITE IN-REC AFTER ADVANCING SRT-N LINES</c>, a
    /// <c>START … KEY</c>, a RETRY count, a subscript — would compile clean and read a sort record area outside any
    /// sort. The walk covers the statement's whole parse subtree, nested subscripts included, and skips exactly:
    /// the FROM and INTO phrases (SR4's exception), the nested imperative statements (each is a statement of its
    /// own and is screened as one, if it is an input-output statement), and the record-name / file-name operand
    /// itself (whose SD case is SR3's, <see cref="ScreenSortMergeFile"/> — one rule reported once). A record
    /// description entry is the 01 and every entry subordinate to it, so the test is on the reference's record.
    /// </para>
    /// <para>⛔ THE RULE STARTS IN COBOL-2002: §1985:XI.3.2.3 SR3 forbids only that "no input-output
    /// statements may be executed for this sort or merge file" (<see cref="ScreenSortMergeFile"/>); it has no rule on
    /// naming an SD record's items as an operand of ANOTHER file's statement (<c>WRITE OF-REC AFTER ADVANCING SW-N
    /// LINES</c> needs only an integer item, §1985:VII.4.7.3 SR4). So below 2002 this screen asks nothing, and from
    /// 2002 the message cites the edition's own rule (<see cref="SortMergeRecordRuleCite"/>).</para></summary>
    public void ScreenSortMergeRecordReferences(Core.StatementContext s, ReferenceResolver refs)
    {
        if (!data.Edition.Edition.SortMergeRecordIsBarredFromInputOutput) return;
        if (InputOutputStatementForms.Of(s, data.Edition.Edition) is not { } statement) return;
        string verb = statement.Start.Text.ToUpperInvariant();
        Walk(statement);

        void Walk(IParseTree node)
        {
            for (int i = 0; i < node.ChildCount; i++)
                switch (node.GetChild(i))
                {
                    case Core.StatementBlockContext or Core.RecordFromPhraseContext or Core.ReadIntoContext:
                        continue;   // SR4's FROM / INTO exception, and the nested statements screened on their own
                    case Core.DataReferenceContext dref:
                        if (dref.Parent is not (Core.RecordNameContext or Core.OpenFileSpecContext))
                            Screen(dref);
                        Walk(dref);   // a subscript of the operand is specified in the statement too
                        continue;
                    case var child:
                        Walk(child);
                        continue;
                }
        }

        void Screen(Core.DataReferenceContext dref)
        {
            if (refs.NamedItem(dref) is not { } named) return;   // an unresolved name is the resolver's to report
            DataItem root = named.Root;
            if (data.Symbols.Files.FileWhoseRecordIs(root) is not { IsSortMerge: true } sd) return;
            using var _ = data.Edition.At(dref);
            data.Edition.Error(DiagnosticCatalog.SortMergeRecordInIoStatement,
                $"{verb} '{WrittenSource.Of(dref)}' — "
                + (ReferenceEquals(root, named) ? "" : $"'{named.DisplayName}' belongs to ")
                + $"'{root.DisplayName}', a record description entry of the sort-merge file '{sd.DisplayName}', and {SortMergeRecordRuleCite}: \"A record description entry associated "
                + "with file-name-1 shall not be specified in an input-output statement other than following the word "
                + "FROM or the word INTO.\" Move the value to a working-storage item first, or name it in the FROM / "
                + "INTO phrase.");
        }
    }

    /// <summary>The citation of the SR4 text in force at the edition being compiled: the rule is SR4 of §2002:13.3.5.2,
    /// of §2014:13.4.5.2 and of §2023:13.4.6.3, in the same words (each --checked); §1985 has none
    /// (<see cref="ScreenSortMergeRecordReferences"/> asks nothing below 2002).</summary>
    private string SortMergeRecordRuleCite
    {
        get
        {
            const string y2002 = "ISO §2002:13.3.5.2 SR4";
            return data.Edition.Edition.Cite(y2002, "ISO §2023:13.4.6.3 SR4", y2002, "ISO §2014:13.4.5.2 SR4");
        }
    }

    /// <summary>The citation of an input-output statement's rule in the edition in force (kb/Work PB4950): COBOL-85 states each
    /// statement once per I-O module, so its rule is the sequential (chapter VII), relative (VIII) or indexed (IX) module's
    /// according to the file's organization; every later edition states it once. Returned as a message prints it, designated by
    /// <c>EditionInfo.CiteRule</c>.</summary>
    /// <param name="sequential">The 1985 rule in the sequential I-O module (also a line-sequential file's).</param>
    /// <param name="relative">The 1985 rule in the relative I-O module.</param>
    /// <param name="indexed">The 1985 rule in the indexed I-O module.</param>
    /// <param name="later">The 2023 rule.</param>
    /// <param name="y2002">The 2002 rule.</param>
    /// <param name="y2014">The 2014 rule.</param>
    public string IoRule(FileModel file, string sequential, string relative, string indexed, string later, string y2002, string y2014) =>
        data.Edition.Edition.CiteRule(file.Organization switch
        {
            FileOrganization.Relative => relative,
            FileOrganization.Indexed => indexed,
            _ => sequential,
        }, later, y2002, y2014);

    /// <summary>⛔ THE ONE SCREEN for the L1–L3 "phrase written where this statement's syntax rules forbid it"
    /// leniency family. Three syntax rules across READ/REWRITE/DELETE say a phrase "shall not be
    /// specified" in a particular access mode or organization, and all three were TOLERATED unconditionally with
    /// a "CCVS-lenient" comment and no strict arm — so at <c>--std 2023</c> strict the compiler accepted source
    /// the standard forbids, silently (measured, not assumed: a REWRITE with INVALID KEY on both a
    /// sequential-organization and a relative-sequential-access file compiled clean and printed no diagnostic).
    /// <para>The severity decision routes through <see cref="EditionContext.Removed"/> — THE policy seam, which
    /// already carries documented-dialect-leniency gating as well as removed-construct gating: an ERROR under
    /// strict, a WARNING under <c>--permissive</c> with the bind UNCHANGED, so the CCVS-85 corpus that motivated
    /// the leniency keeps compiling and keeps its existing semantics. Never a local <c>Permissive</c> test and
    /// never a parallel <c>Lenient()</c> method.</para>
    /// <para>Returns true when the phrase is forbidden (the caller may still bind it — under permissive it must,
    /// and under strict the compile has already failed), so a call site reads as a screen, not a branch.</para></summary>
    /// <param name="forbidden">Whether the rule's condition holds — computed by the caller, since only it knows
    /// the statement's own access-mode/organization test.</param>
    /// <param name="phrase">The phrase as the program wrote it, e.g. "INVALID KEY".</param>
    /// <param name="verb">The statement, e.g. "REWRITE".</param>
    /// <param name="because">The rule's own condition, quoted from it, e.g. "a file with sequential organization".</param>
    /// <param name="citation">The §/SR, e.g. "ISO §2023:14.9.35.3 SR2".</param>
    public bool ScreenForbiddenPhrase(bool forbidden, string phrase, string verb, string because, string citation)
    {
        if (!forbidden) return false;
        data.Edition.Removed(DiagnosticCatalog.IoPhraseForbiddenHere.Code,
            $"the {phrase} phrase shall not be specified for a {verb} statement that references {because} "
            + $"({citation})");
        return true;
    }

    /// <summary>READ … PREVIOUS on a file whose records end at a line delimiter is refused (COBOL1720), by the rule each edition has.
    /// COBOL-2023, which has the line sequential file, forbids it: "The phrase PREVIOUS shall not be specified if FILE ORGANIZATION LINE
    /// SEQUENTIAL is specified in the file control entry for file-name-1" (§2023:14.9.30.3 SR7). COBOL-2002 and COBOL-2014 have no such
    /// file and no such rule: the file is a sequential file whose RECORD DELIMITER clause names LINE-SEQUENTIAL, a method this
    /// implementation provides (docs/conformance/7/DOC-A.1-150.md). There PREVIOUS is processor-dependent (§2002:B.3 item 25, §2014:A.3
    /// item 33), and an implementation may support a subset it documents (§2002:3.1.5, §2014:3.2.5): this one reads no
    /// line-delimited file in reverse order, and the message says that it is this implementation's limit.</summary>
    public void CheckReadPreviousOrganization(FileModel file)
    {
        if (file.Organization is not FileOrganization.LineSequential) return;
        var edition = data.Edition.Edition;
        if (DialectBehaviors.IsActive(DialectBehavior.LineSequentialFileRules, edition.Year))
        {
            ScreenForbiddenPhrase(true, "PREVIOUS", "READ", "a file with line sequential organization", "ISO §2023:14.9.30.3 SR7");
            return;
        }
        data.Edition.Removed(DiagnosticCatalog.IoPhraseForbiddenHere.Code,
            $"READ '{file.DisplayName}' PREVIOUS — the records of the file end at a line delimiter, and WiseOwl COBOL does not read such "
            + "a file in reverse order (WiseOwl COBOL's conformance statement, section 7, DOC-A.1-150; the PREVIOUS phrase is "
            + $"processor-dependent, ISO {edition.CiteFrom2002("§2002:B.3 item 25", "§2023:A.3 item 39", y2014: "§2014:A.3 item 33")})");
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:14.9.30.3 SR6 — "None of the phrases ADVANCING, AT END, NEXT,
    /// NOT AT END, or PREVIOUS shall be specified if ACCESS MODE RANDOM is specified in the file control entry
    /// for file-name-1." Both READ binder arms call THIS: the rule is about the file control entry's access
    /// mode, which every organization has, and a copy per arm is how §2023:14.9.30.3's other phrase rules came to be
    /// enforced on one arm only. ⚠ On the SEQUENTIAL-organization arm it is
    /// DEFENCE IN DEPTH, not the only guard: §2023:12.4.5.5.2 SR2 ("The DYNAMIC and RANDOM phrases shall not be
    /// specified for a sequential file") is screened at the FILE CONTROL ENTRY
    /// (<c>FileControlKeyScreen</c>, COBOL1858), so <c>IsSequential &amp;&amp; AccessMode is Random</c>
    /// does not reach a statement at all. It stays because it is the STATEMENT's own rule and costs a
    /// field test — never because the entry rule might be missing.
    /// <para>The message names EVERY phrase the statement actually wrote — the at-end bracket carries choice
    /// indicators (§2023:5.2.6.4), so AT END and NOT AT END can both be present and both are named.</para></summary>
    public bool CheckReadRandomAccessPhrases(FileModel file, bool advancing, bool atEnd, bool notAtEnd,
        bool next, bool previous)
    {
        if (file.AccessMode != FileAccessMode.Random) return true;
        if (WrittenSequentialReadPhrases(advancing, atEnd, notAtEnd, next, previous) is not { Length: > 0 } present)
            return true;
        ScreenForbiddenPhrase(true, present, "READ",
            "a file whose file control entry specifies ACCESS MODE RANDOM",
            IoRule(file, "§1985:VII.4.4.2", "§1985:VIII.4.5.3 SR4", "§1985:IX.4.5.3 SR6", "§2023:14.9.30.3 SR6",
                "§2002:14.8.29.2 SR6", "§2014:14.9.29.2 SR5"));
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF COBOL-85's "THE NEXT PHRASE MUST BE SPECIFIED FOR FILES IN DYNAMIC ACCESS MODE, WHEN
    /// RECORDS ARE TO BE RETRIEVED SEQUENTIALLY" — §1985:VIII.4.5.3 SR3 (relative) and §1985:IX.4.5.3 SR5
    /// (indexed). The 1985 READ of both organizations prints AT END and NOT AT END in format 1 only, and format 1 is the
    /// sequential retrieval (format 2, the random one, carries INVALID KEY), so a READ of a dynamic-access file that writes
    /// either phrase is a sequential read and must write NEXT. COBOL-2002 and later imply the NEXT phrase from those
    /// phrases (§2023:14.9.30.3 SR9), so the requirement is the 1985 dialect's alone, and <c>KeyedIoBinder.BindRead</c> binds the READ as the implied
    /// NEXT it reads either way, the refusal being reported beside it. A PREVIOUS phrase written in NEXT's place is the edition gate's (COBOL0900). Returns true when the statement conforms.</summary>
    public bool CheckReadDynamicNextWritten(FileModel file, bool atEnd, bool notAtEnd, bool next, bool previous)
    {
        if (!data.Edition.Edition.DynamicReadWritesNext || file.AccessMode != FileAccessMode.Dynamic || next || previous || !(atEnd || notAtEnd))
            return true;
        // Each organization's rule is quoted as its own module prints it: the indexed SR5 has a comma the relative SR3 lacks.
        string rule = file.Organization == FileOrganization.Indexed
            ? "§1985:IX.4.5.3 SR5: \"The NEXT phrase must be specified for files in dynamic access mode, when records are to be "
              + "retrieved sequentially\""
            : "§1985:VIII.4.5.3 SR3: \"The NEXT phrase must be specified for files in dynamic access mode when records are to be "
              + "retrieved sequentially\"";
        data.Edition.Error(DiagnosticCatalog.ReadDynamicNextRequired,
            $"READ of {file.Organization.ToString().ToLowerInvariant()} file '{file.DisplayName}' (ACCESS MODE IS DYNAMIC) retrieves "
            + $"sequentially but specifies no NEXT phrase ({rule})");
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF "THE FROM / INTO OPERAND SHALL NOT BE THE FILE'S RECORD AREA" —
    /// §1985:IX.4.5.3 SR1 and its nine siblings, §2002:14.8.29.2 SR2 and its four (<see cref="RecordAreaRule"/> words each).
    /// Asked by <c>MoveBinder.BindFromPhrase</c> (WRITE, REWRITE, RELEASE: the sender) and by <see cref="CheckIntoReceiver"/>
    /// (READ, RETURN: the receiver), the two funnels every FROM and INTO phrase passes through, so the next phrase of
    /// the family inherits it. The decision is <see cref="StorageSharing.IsRecordAreaOf"/>; the edition scope is
    /// <see cref="RecordAreaRule.InForce"/> (COBOL-2014 dropped the rule, §2014:E.3, for the overlapping-operand rules
    /// COBOL-2023 keeps, §2023:14.6.10).
    /// Returns true when the operand is acceptable; false after reporting.</summary>
    public bool CheckPhraseOperandIsNotRecordArea(FileModel file, Place operand, RecordAreaVerb verb, string statement)
    {
        using var atOperand = data.Edition.On(operand);
        if (!data.Edition.Edition.PhraseOperandIsOutsideRecordArea || !StorageSharing.IsRecordAreaOf(file, operand)) return true;
        var (cite, words) = RecordAreaRule.Describe(verb, file.Organization, data.Edition.Edition.Year);
        data.Edition.Error(DiagnosticCatalog.IoPhraseOperandIsRecordArea,
            // The operand's own item names it: a reference modification or a table element of the record names no item of its own
            // (DenotedItem is null for the slice), and the message names the item its storage is taken from.
            $"{statement} {operand.Item.DisplayName}: the operand names the record area of file '{file.DisplayName}' "
            + $"({cite}: \"{words}\")");
        return false;
    }

    /// <summary>The phrases ISO §2023:14.9.30.3 SR6 lists, which only a sequential (Format 1) READ prints —
    /// "ADVANCING, AT END, NEXT, NOT AT END, or PREVIOUS" — as the statement wrote them, joined with " / ", or
    /// null when it wrote none. ⛔ THE ONE LIST: <see cref="CheckReadRandomAccessPhrases"/> (SR6 itself) and
    /// <see cref="CheckReadKeyFormat"/> (the same phrases beside a KEY phrase) both name what the statement
    /// ACTUALLY wrote from it, so the two diagnostics cannot disagree about which words make a READ sequential.</summary>
    private static string? WrittenSequentialReadPhrases(bool advancing, bool atEnd, bool notAtEnd, bool next,
        bool previous)
    {
        var present = new List<string>();
        if (advancing) present.Add("ADVANCING");
        if (atEnd) present.Add("AT END");
        if (notAtEnd) present.Add("NOT AT END");
        if (next) present.Add("NEXT");
        if (previous) present.Add("PREVIOUS");
        return present.Count == 0 ? null : string.Join(" / ", present);
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF "A READ WITH A KEY PHRASE IS A FORMAT 2 (RANDOM) READ",
    /// asked of an INDEXED file after <see cref="CheckReadKeyOrganization"/> (SR10) has passed. ISO §2023:14.9.30.2
    /// prints the KEY phrase in Format 2 only, and Format 2 prints none of the phrases ADVANCING, AT END, NEXT,
    /// NOT AT END or PREVIOUS; §2023:14.9.30.4 GR19: "An implicit or explicit NEXT phrase or a PREVIOUS phrase results
    /// in a sequential read: otherwise, the read is a random read and the rules for format 2 apply." The statement
    /// is refused in either of two ways, and the message names the one that applies, never the other:
    /// <list type="number">
    /// <item><b>It writes a sequential-read phrase beside the KEY phrase</b> (<c>READ f NEXT KEY IS k</c>): the
    /// message names every such phrase the statement wrote, from the list SR6 itself names.</item>
    /// <item><b>It writes none and the file's access mode is SEQUENTIAL</b> (written, or assumed when the ACCESS
    /// MODE clause is absent, §2023:12.4.5.5.3 GR1): ⛔ <b>THE READING IS THE ONE THE BINDER AND ITS SIBLING SCREEN
    /// ALREADY USE.</b> §2023:14.9.30.3 SR8 ("If neither the NEXT phrase nor the PREVIOUS phrase is specified and ACCESS
    /// MODE SEQUENTIAL is specified in the file control entry for file-name-1, the NEXT phrase is implied")
    /// supplies the NEXT phrase, GR19 makes a statement with an implicit NEXT a sequential read, and a sequential
    /// read has no KEY phrase to bind. That is how <c>KeyedIoBinder.BindRead</c> chooses <see cref="ReadKind.Next"/>
    /// and how the INVALID KEY screen on a sequential-organization READ words its refusal
    /// (<see cref="DiagnosticCatalog.IoPhraseForbiddenHere"/>: a READ that binds sequential, by SR8, SR9 or GR19, is a
    /// Format-1 read, at its two READ sites), so
    /// the two diagnostics cannot explain the same shape by contradictory readings of SR8 and GR19. The statement
    /// has no phrase in it that is wrong: the FILE is the wrong mode for it, so the message names the access mode
    /// and the implied NEXT, never a phrase the statement wrote. Random retrieval needs ACCESS MODE RANDOM
    /// (§2023:12.4.5.5.3 GR3) or DYNAMIC (GR4: "accessed sequentially, randomly, or both").</item></list>
    /// An ACCESS MODE RANDOM file is not asked: <see cref="CheckReadRandomAccessPhrases"/> has already named every
    /// sequential-read phrase against SR6 (a warning under <c>--permissive</c> with the bind unchanged, so the
    /// KEY phrase still binds as the random read it is), and a second diagnostic for the same words would only
    /// repeat it. A hard error at every edition, where the INVALID KEY screen is a strict-error/permissive-warning
    /// seam: a dead INVALID KEY arm selects no record, so tolerating it changes nothing the program reads, but the
    /// KEY phrase selects the record, and binding the implied-NEXT read would silently read a different one
    /// (GnuCOBOL does exactly that: "KEY ignored with sequential READ"). Returns true when the statement
    /// conforms.</summary>
    public bool CheckReadKeyFormat(FileModel file, bool advancing, bool atEnd, bool notAtEnd, bool next,
        bool previous)
    {
        if (file.AccessMode == FileAccessMode.Random) return true;
        var ed = data.Edition.Edition;
        string? refusal = WrittenSequentialReadPhrases(advancing, atEnd, notAtEnd, next, previous) is { } phrases
            ? $"the KEY phrase belongs to the random READ (Format 2), whose general format prints none of the phrases "
                + $"ADVANCING, AT END, NEXT, NOT AT END or PREVIOUS ({ed.CiteRule("§1985:IX.4.5.2", "§2023:14.9.30.2", y2002: "§2002:14.8.29.1", y2014: "§2014:14.9.29.1")}), and this statement specifies {phrases}; "
                + $"those phrases make a sequential read ({ed.CiteRule("§1985:IX.4.5.3 SR4", "§2023:14.9.30.4 GR19", y2002: "§2002:14.8.29.3 GR16", y2014: "§2014:14.9.29.3 GR17")}), which has no KEY phrase"
            : file.AccessMode == FileAccessMode.Sequential
                ? "the file's access mode is SEQUENTIAL"
                    + (file.AccessModeWritten ? "" : $" (the ACCESS MODE clause is not specified, so sequential access is assumed, {ed.CiteRule("§1985:IX.2.4.4 GR1", "§2023:12.4.5.5.3 GR1", y2002: "§2002:12.3.4.4.3 GR1", y2014: "§2014:12.4.4.4.3 GR1")})")
                    + $", so the NEXT phrase is implied ({ed.CiteRule("§1985:IX.4.5.4 GR2", "§2023:14.9.30.3 SR8", y2002: "§2002:14.8.29.2 SR7", y2014: "§2014:14.9.29.2 SR6")}) and the READ is a sequential read ({ed.CiteRule("§1985:IX.4.5.3 SR4", "§2023:14.9.30.4 GR19", y2002: "§2002:14.8.29.3 GR16", y2014: "§2014:14.9.29.3 GR17")}), "
                    + $"which has no KEY phrase: the KEY phrase belongs to the random READ (Format 2, {ed.CiteRule("§1985:IX.4.5.3 SR6", "§2023:14.9.30.2", y2002: "§2002:14.8.29.1", y2014: "§2014:14.9.29.1")}); specify "
                    + $"ACCESS MODE IS RANDOM, or DYNAMIC to read both ways ({ed.CiteRule("§1985:IX.2.4.4 GR3, GR4", "§2023:12.4.5.5.3 GR3, GR4", y2002: "§2002:12.3.4.4.3 GR3, GR4", y2014: "§2014:12.4.4.4.3 GR3, GR4")})"
                : null;
        if (refusal is null) return true;
        data.Edition.Error(DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY on '{file.DisplayName}': {refusal}");
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:13.4.5.3 SR3c — "When no record description entries are specified:
    /// … c) an INTO phrase shall be specified on all READ statements associated with the file." The
    /// rule is about the FILE DESCRIPTION ENTRY, which every organization has, so <c>SequentialIoBinder.BindRead</c>
    /// asks it BEFORE its organization reroute and the relative arm (<c>KeyedIoBinder.BindRead</c>) is under it too
    /// (feedback_two_arm_dispatch). The record area such a READ fills is §2023:14.9.30.4 GR6's implied entry, which has no
    /// record-name, so without INTO the program could never see what it read.
    /// <para>SR3 b) — the WRITE/REWRITE half — has no screen of its own because none can be reached: the
    /// record-name-1 alternative names "a logical record in the file section" (§2023:14.9.51.3 SR5, §2023:14.9.35.3 SR1), which
    /// a record-less entry does not have, so the <c>FILE file-name-1</c> alternative (Annex A.4.13) is the only
    /// WRITE and REWRITE such a file can bind.</para>
    /// <para>A hard error at every edition: the source states a READ the standard gives no meaning, so there is no
    /// lenient corpus to protect and nothing for <c>--permissive</c> to keep. Returns true when the statement
    /// conforms; the caller still binds it, the compile having already failed.</para>
    /// <para>⛔ NOT ASKED OVER A REFUSED ENTRY. SR3 speaks of an entry it PERMITS to omit its record descriptions; where the
    /// entry itself was refused for omitting them (COBOL1837 — every such entry at COBOL-85, an indexed one at every edition),
    /// the READ is that error's consequence, and a second report under this rule would be a cascade (kb/Work PB7397). So the
    /// rule is reached at COBOL-2002 and later only, and cites those editions.</para></summary>
    public bool CheckReadIntoOnRecordLessFile(FileModel file, bool intoWritten)
    {
        if (intoWritten || !file.HasNoRecordDescriptionEntries || file.RecordLessEntryRefused) return true;
        data.Edition.Error(DiagnosticCatalog.RecordLessFdReadWithoutInto, $"READ {file.DisplayName}: the file "
            + "description entry specifies no record description entries, so an INTO phrase shall be specified on "
            + "all READ statements associated with the file ("
            + data.Edition.Edition.CiteRuleFrom2002("§2002:13.3.4.2 SR3c", "§2023:13.4.5.3 SR3c", "§2014:13.4.4.2 SR3c")
            + ") — its record area is the implied record of "
            + data.Edition.Edition.CiteFrom2002("§2002:14.8.29.3 GR5", "§2023:14.9.30.4 GR6", "§2014:14.9.29.3 GR6") + ", which has no name"
            + ", and only READ … INTO can deliver the record. Write "
            + $"READ {file.DisplayName} INTO identifier, or describe the record under the FD.");
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:14.9.30.3 SR10 — "The KEY phrase may be specified only if
    /// ORGANIZATION IS INDEXED is specified in the file control entry for file-name-1." The rule names an
    /// ORGANIZATION, so it cannot live on one organization's binder arm: it was enforced only in
    /// <c>KeyedIoBinder.BindRead</c> (which reaches RELATIVE) while <c>SequentialIoBinder.BindRead</c> — the arm
    /// every SEQUENTIAL and LINE SEQUENTIAL file takes — never called <c>readKey()</c> at all, so the phrase was
    /// parsed and dropped without a word. Returns true when the organization admits the
    /// phrase.</summary>
    public bool CheckReadKeyOrganization(FileModel file)
    {
        if (file.Organization == FileOrganization.Indexed) return true;
        data.Edition.Error(DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY on '{file.DisplayName}': the KEY phrase may be "
            + $"specified only when ORGANIZATION IS INDEXED ({data.Edition.Edition.CiteRule("§1985:IX.4.5.2", "§2023:14.9.30.3 SR10", y2002: "§2002:14.8.29.2 SR9", y2014: "§2014:14.9.29.2 SR8")})");
        return false;
    }

    /// <summary>⛔ THE ONE SCREEN for the MIRROR of <see cref="ScreenForbiddenPhrase"/>: a phrase the printed
    /// general format shows WITHOUT brackets, and that the program omitted. ISO §2023:5.2.6.2 makes
    /// brackets the ONLY convention that lets a portion of a format be omitted and §2023:5.2.2 makes an underlined
    /// keyword required subject to those conventions, so an unbracketed phrase line is MANDATORY — a grammar
    /// that writes it <c>phrase?</c> under-rejects, which is the falsely-PERMISSIVE twin of the transcription's
    /// falsely-restrictive OCR bias.
    /// <para>⚠ THIS IS A HARD ERROR AT EVERY EDITION, deliberately NOT routed through
    /// <see cref="EditionContext.Removed"/> the way its forbidden-phrase mirror is. That seam exists because the
    /// CCVS-85 corpus really does write the phrases §2023:14.9.30.3 SR6 forbids, and tolerating them leaves the bind
    /// UNCHANGED. Nothing is lenient about the omission this screen catches: measured over
    /// <c>conformance-suite</c> and <c>tests/nist</c>, every RETURN in them writes its AT END, and a
    /// permissive arm would keep alive exactly the wrong answer — control falling THROUGH a
    /// RETURN at end of data onto an undefined record area (§2023:14.9.34.4 GR3).</para>
    /// <para>⚠ It is screened HERE and not in the grammar on purpose. The grammar already produces a tree the
    /// binder can read, and a bind-time diagnostic can NAME the omitted phrase, the statement and the clause,
    /// where an ANTLR parse error can only report an unexpected token. Making the phrase mandatory in the
    /// grammar would also make the §2023:14.9.34.3 SR4 reversed spelling report as a token-level surprise. The
    /// grammar rule carries a comment pointing here; <c>RequiredFormatPhraseDriftTests</c> re-derives from the
    /// transcription that RETURN's AT END is still the only §2023:14.9 CONDITIONAL-PHRASE line this applies to. The other
    /// callers are the unbracketed lines of SEND (§2023:14.9.38.2: END-SEND in both formats, Format 1's RETURNING;
    /// <c>DeclinedFacilityBinder.ScreenSendRequiredPhrases</c>), found by the inverse class of
    /// <c>scripts/spec/audit_grammar_optional_words.py</c>, which a grammar rule's <c>audit:required-word</c> line
    /// answers by naming the member that screens the word.</para>
    /// <para>Returns true when the phrase was omitted, so a call site reads as a screen, not a branch. The
    /// caller may still bind the statement — the compile has already failed.</para></summary>
    /// <param name="omitted">Whether the phrase is absent — computed by the caller, which alone knows how its
    /// own parse tree spells the phrase's presence.</param>
    /// <param name="phrase">The phrase as the format prints it, e.g. "AT END".</param>
    /// <param name="verb">The statement, e.g. "RETURN".</param>
    /// <param name="because">Why the format makes it mandatory, in the format's own terms.</param>
    /// <param name="citation">The §, e.g. "ISO §2023:14.9.34.2".</param>
    public bool ScreenOmittedRequiredPhrase(bool omitted, string phrase, string verb, string because, string citation)
    {
        if (!omitted) return false;
        data.Edition.Error(DiagnosticCatalog.FormatRequiredPhraseOmitted,
            $"the {phrase} phrase is required on every {verb} statement and is omitted — {because} "
            + $"({citation}; brackets are the only convention that makes a portion of a general format "
            + $"omissible, {data.Edition.Edition.CiteRule("§1985:IV.2.1.4", "§2023:5.2.6.2", y2002: "§2002:5.1.5.1", y2014: "§2014:5.2.5.1")})");
        return true;
    }

    /// <summary>⛔ THE ONE AND ONLY ENFORCEMENT OF ISO §2023:14.9.27.3 SR8 — "When file-name-1 is not subject to an
    /// APPLY COMMIT clause, then if the sharing phrase is omitted from the OPEN statement and the ALL phrase is
    /// specified in the SHARING clause of the file control entry for file-name-1 or if the ALL phrase is
    /// specified on the OPEN statement, the LOCK MODE clause shall be specified in the file control entry for
    /// file-name-1." The rule is a SYNTAX RULE OF THE OPEN STATEMENT about file-name-1, so the OPEN binder is
    /// its only possible home; a second copy at the file control entry would have to drop the
    /// antecedent — the antecedent names an OPEN statement the SELECT cannot see, and its leading conjunct names
    /// an I-O-CONTROL clause bound later — and so would reject legal source while double-reporting the violations.
    /// <para>THE ANTECEDENT IS WRITTEN OUT IN FULL, IN THE RULE'S OWN ORDER. (1) The leading conjunct: a file
    /// subject to an APPLY COMMIT clause is EXEMPT, and the exemption is load-bearing rather than decorative
    /// because §2023:12.4.5.9.3 SR1 forbids writing a LOCK MODE clause "for a file that is the subject of an APPLY
    /// COMMIT clause" — without the exemption the two rules would make such a file unwritable; the clause is accepted
    /// for every organization §2023:9.1.18.2 admits. (2) The two disjuncts collapse to ONE test on the EFFECTIVE sharing mode, which is what the
    /// caller passes: <c>sharing ?? file.Sharing</c> is the ALL phrase when the OPEN group wrote one and the
    /// file control entry's clause when it did not (§2023:14.9.27.4 GR23), which is exactly "[ALL on the OPEN]" OR
    /// "[phrase omitted AND the SELECT says ALL]". A phrase that is present and is NOT ALL satisfies neither
    /// disjunct, and a file with no OPEN statement is never asked at all — both are legal.</para>
    /// <para>Pure: returns false when the rule is violated so a call site reads as a screen.</para></summary>
    public bool CheckOpenSharingAllOther(FileModel file, SharingMode? effectiveSharing)
    {
        if (file.SubjectToApplyCommit) return true;   // SR8's leading conjunct — cf. §2023:12.4.5.9.3 SR1
        if (!(effectiveSharing is SharingMode.AllOther && file.LockMode is null)) return true;
        data.Edition.Error(DiagnosticCatalog.OpenSharingAllRequiresLockMode, $"OPEN of file '{file.DisplayName}' with SHARING WITH ALL OTHER "
            + "requires the file to have a LOCK MODE clause ("
            + data.Edition.Edition.CiteRuleFrom2002("§2002:14.8.26.2 SR6", "§2023:14.9.27.3 SR8", y2014: "§2014:14.9.26.2 SR6") + ")");
        return false;
    }

    /// <summary>⛔ THE ONE SCREEN for the OPEN statement's per-file-name TAPE PHRASE — both alternatives of
    /// §2023:14.9.27.2's <c>[ REVERSED | WITH NO REWIND ]</c> bracket, over ONE table
    /// (<see cref="OpenTapePhraseRule"/>, one NAMED row per phrase behind
    /// <see cref="OpenTapePhraseRule.For"/>). Each phrase constrains the same two axes — the file's ORGANIZATION
    /// and its group's OPEN MODE — so the table has a column per axis and the next tape phrase is a ROW, not a
    /// third pair of methods. Returns true when the phrase stands; false when it was REPORTED and the caller
    /// shall drop it (both rules are screens, not branches: §2023:14.9.27.3's violations are reported and the
    /// statement still binds, so the run-time phrase effects only ever see combinations their general rules
    /// define).
    /// <para>NO REWIND's two rules are §2023:14.9.27.3 SR5 — <i>"The NO REWIND phrase may be specified only for
    /// sequential files"</i>, the EXACT twin of the CLOSE rule §2023:14.9.6.3 SR1 that <c>BindClose</c> enforces as
    /// COBOL1693, which is why the OPEN half went unchecked for so long — and SR6, <i>"The NO REWIND phrase
    /// may be specified only when the INPUT or OUTPUT phrase is specified"</i>, which §2023:14.9.27.4 GR12a
    /// corroborates by naming only EXTEND as the mode that suppresses the positioning the phrase talks about.
    /// SR5's predicate is ORGANIZATION, not access mode — §2023:9.1.7.2 puts record sequential and line sequential
    /// both under sequential organization — and it is what makes §2023:14.9.27.4 GR11 answerable: GR11 keys on the
    /// storage medium and a relative or indexed file is category (d) Non-sequential under §2023:14.9.6.4 GR2 — a
    /// category for which §2023:14.9.27.4 defines no NO REWIND effect in either GR11 or GR12.</para>
    /// <para>REVERSED's two rules come from the COBOL-85 general format this repository does not hold
    /// (VERSION_CHANGE_REFERENCE row 7.12): the INPUT group only, and — one step NARROWER than its sibling —
    /// record sequential organization only, because the phrase's whole effect is the backward retrieval
    /// §2023:14.9.30.4 GR21c defines and §2023:14.9.30.3 SR7 denies the backward walk to LINE SEQUENTIAL
    /// organization.</para></summary>
    public bool CheckOpenTapePhrase(FileModel file, BoundOpenMode mode, BoundOpenTapePhrase phrase)
    {
        if (phrase is BoundOpenTapePhrase.None) return true;
        var rule = OpenTapePhraseRule.For(phrase);
        if (!rule.AdmitsOrganization(file))
        {
            data.Edition.Error(rule.OrganizationCode,
                $"OPEN '{file.DisplayName}' {rule.Phrase} — the phrase may be specified only for "
                + $"{rule.OrganizationFace} files ({rule.OrganizationClauseIn(data.Edition.Edition)})");
            return false;
        }
        if (!rule.Modes.Contains(mode))
        {
            data.Edition.Error(rule.OpenModeCode,
                $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' {rule.Phrase} — the phrase may be specified only "
                + $"when the {string.Join(" or ", rule.Modes.Select(OpenModeFace))} phrase is specified "
                + $"({rule.OpenModeClauseIn(data.Edition.Edition)})");
            return false;
        }
        return true;
    }

    /// <summary>⛔ THE ONE SCREEN for the OPEN statement's syntax rules that pair a group's OPEN MODE with a
    /// property of the FILE — the two rules that had no site at all:
    /// <list type="bullet">
    /// <item>§2023:14.9.27.3 SR1 — <i>"The OPEN statement for a report file shall not contain the INPUT phrase or the
    /// I-O phrase."</i> §2023:13.18.46.3 SR3 states the same boundary from the file's side ("the OPEN statement with the
    /// OUTPUT or EXTEND phrase").</item>
    /// <item>§2023:14.9.27.3 SR2 — <i>"The EXTEND phrase shall be specified only if the access mode of the file
    /// connector referenced by file-name-1 is sequential and the LINAGE clause is not specified in the file
    /// description entry for file-name-1."</i> ONE sentence, TWO conjuncts, and it keys on the ACCESS MODE, not the
    /// organization, so EXTEND stays legal on a relative or indexed file with ACCESS MODE IS SEQUENTIAL. Both
    /// conjuncts are reported when both fail — every rule a statement violates is reported.</item>
    /// </list>
    /// The rules that pair the TAPE PHRASE with the mode (SR5/SR6) are <see cref="CheckOpenTapePhrase"/>'s; SR8 is
    /// <see cref="CheckOpenSharingAllOther"/>'s; SR9 (<i>"The I-O phrase shall not be specified if the FORMAT clause is specified in the file
    /// description entry for file-name-1"</i>, §2023:14.9.27.3 SR9; §2002:14.8.26.2 SR7) is the third screen below. The X3.23-1985 multiple file reel rules (§1985:VII.4.3.3 SR2,
    /// §1985:VII.4.3.4 GR20d read the file's <see cref="FileModel.MultipleFileReels"/>. Pure: false when a rule was violated and reported; the
    /// statement still binds (a screen, not a branch — the compile has already failed).</summary>
    public bool CheckOpenModeForFile(FileModel file, BoundOpenMode mode)
    {
        bool ok = true;
        if (file.IsReportFile && mode is BoundOpenMode.Input or BoundOpenMode.IO)
        {
            data.Edition.Error(DiagnosticCatalog.OpenReportFileMode,
                $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' — a report file shall not be opened INPUT or I-O "
                + $"({data.Edition.Edition.CiteRule("§1985:XIII.4.5.3 SR1", "§2023:14.9.27.3 SR1; §2023:13.18.46.3 SR3",
                y2002: "§2002:14.8.26.2 SR1; §2002:13.16.44.2 SR3", y2014: "§2014:14.9.26.2 SR1; §2014:13.18.46.2 SR3")})");
            ok = false;
        }
        if (file.Format is not null && mode is BoundOpenMode.IO)
        {
            data.Edition.Error(DiagnosticCatalog.FormatClauseViolation,
                $"OPEN I-O '{file.DisplayName}' — the file description entry specifies a FORMAT clause, and the I-O phrase shall not be specified for such a file "
                + $"({FormatOpenIoRule})");
            ok = false;
        }
        var extendRefusals = mode is BoundOpenMode.Extend ? file.ExtendRefusals : ExtendRefusal.None;   // the model's ONE rule
        if (extendRefusals.HasFlag(ExtendRefusal.AccessMode))
        {
            data.Edition.Error(DiagnosticCatalog.OpenExtendAccessLinage,
                $"OPEN EXTEND '{file.DisplayName}' — the file's access mode is "
                + $"{file.AccessMode.ToString().ToUpperInvariant()}; EXTEND requires sequential access "
                + $"({data.Edition.Edition.CiteRule(file.Organization is FileOrganization.Indexed ? "§1985:IX.4.4.3 SR1" : "§1985:VIII.4.4.3 SR1", "§2023:14.9.27.3 SR2",
                y2002: "§2002:14.8.26.2 SR2", y2014: "§2014:14.9.26.2 SR2")})");
            ok = false;
        }
        if (extendRefusals.HasFlag(ExtendRefusal.Linage))
        {
            data.Edition.Error(DiagnosticCatalog.OpenExtendAccessLinage,
                $"OPEN EXTEND '{file.DisplayName}' — the file description entry specifies a LINAGE clause, which "
                + $"EXTEND does not admit ({data.Edition.Edition.CiteRule("§1985:VII.4.3.3 SR3", "§2023:14.9.27.3 SR2", y2002: "§2002:14.8.26.2 SR2", y2014: "§2014:14.9.26.2 SR2")})");
            ok = false;
        }
        // The X3.23-1985 multiple file reel rules: the MULTIPLE FILE TAPE clause is the program's statement
        // that a file shares a reel (§1985:VII.2.11.3 GR1), which OPEN's SR2 and GR20 d then read.
        // SR2 (no EXTEND on a multiple file reel) is the Sequential I-O OPEN's; a report file's OPEN is the Report Writer's, whose SR1 admits
        // OUTPUT or EXTEND and does not restate it (§1985:XIII.4.5.3 SR1), so only GR20 d (restated by the Report Writer) reaches it.
        if (file.MultipleFileReels.Count > 0)
        {
            if (extendRefusals.HasFlag(ExtendRefusal.MultipleFileReel))
            {
                data.Edition.Error(DiagnosticCatalog.OpenExtendMultipleFileReel,
                    $"OPEN EXTEND '{file.DisplayName}' — the file is named in a MULTIPLE FILE TAPE clause, so it resides on a "
                    + "multiple file reel, for which the EXTEND phrase must not be specified (§1985:VII.4.3.3 SR2)");
                ok = false;
            }
            foreach (var member in file.MultipleFileReels.SelectMany(r => r.Members).Distinct().Where(f => !f.IsSequential))
            {
                data.Edition.Error(DiagnosticCatalog.OpenMultipleFileReelNotSequential,
                    $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' — the file resides on a multiple file reel with "
                    + $"'{member.DisplayName}', whose organization is {member.OrganizationFace(data.Edition.Edition)}; each of the files of a multiple "
                    + "file reel must be a sequential file (§1985:VII.4.3.4 GR20d)");
                ok = false;
            }
        }
        return ok;
    }

    /// <summary>The written form of an open mode, for a diagnostic (§2023:14.9.27.2's four phrase words).</summary>
    private static string OpenModeFace(BoundOpenMode mode) => mode switch
    {
        BoundOpenMode.Output => "OUTPUT",
        BoundOpenMode.Extend => "EXTEND",
        BoundOpenMode.IO => "I-O",
        _ => "INPUT",
    };


    /// <summary>§2023:14.9.51.3 SR19 (the silent-drop bug class) — the END-OF-PAGE / NOT END-OF-PAGE phrase requires
    /// a LINAGE clause in the file's file description entry.</summary>
    public bool CheckWriteEopLinage(FileModel file)
    {
        if (file.Linage is not null) return true;
        data.Edition.Error(DiagnosticCatalog.WriteEndOfPageWithoutLinage, $"WRITE END-OF-PAGE on file '{file.DisplayName}', whose file "
            + $"description entry has no LINAGE clause ({data.Edition.Edition.CiteRuleByChain("§2023:14.9.51.3 SR19", y2002: "§2002:14.8.47.2 SR18", y2014: "§2014:14.9.47.2 SR18")})");
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR18 — <i>"The phrases ADVANCING PAGE and END-OF-PAGE shall not both be specified in a
    /// single WRITE statement."</i> The END-OF-PAGE phrase is the AT phrase (GR27 b)'s imperative-statement-1);
    /// SR19 and GR28 name the NOT END-OF-PAGE phrase separately, so the caller passes true only when the WRITE
    /// carries ADVANCING PAGE AND the AT phrase.</summary>
    public bool CheckWriteEopAdvancingPage(bool advancingPageWithAtEop)
    {
        if (!advancingPageWithAtEop) return true;
        data.Edition.Error(DiagnosticCatalog.WriteAdvancingPageWithEndOfPage, "WRITE ADVANCING PAGE with an END-OF-PAGE phrase: the two "
            + "shall not both be specified in a single WRITE statement ("
            + data.Edition.Edition.CiteRuleByChain("§2023:14.9.51.3 SR18", y2002: "§2002:14.8.47.2 SR17", y2014: "§2014:14.9.47.2 SR17") + ")");
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR17 — <i>"The BEFORE and AFTER phrases shall not both be specified if the PAGE
    /// phrase is specified."</i> The pair itself is a COBOL-2023 addition (Annex §2023:E.3.3 item 2, gated in
    /// <c>VersionConformancePass</c>); this is the one SYNTAX rule that narrows it, and it lives here beside
    /// SR18 and SR19 rather than inside the WRITE binder's operand plumbing.</summary>
    public bool CheckWriteBeforeAfterPage(bool bothWords, bool advancingPage)
    {
        if (!(bothWords && advancingPage)) return true;
        data.Edition.Error(DiagnosticCatalog.WriteBeforeAfterAdvancingPage,
            "WRITE BEFORE and AFTER ADVANCING PAGE: the BEFORE and AFTER phrases shall not both be specified if "
            + "the PAGE phrase is specified (ISO §2023:14.9.51.3 SR17)");
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR13 — with a LINAGE clause, the ADVANCING phrase shall not name a SPECIAL-NAMES
    /// mnemonic (the caller resolves the mnemonic test through the per-unit registry).</summary>
    public bool CheckWriteAdvancingMnemonic(FileModel file, bool advancingNamesMnemonic)
    {
        if (!(file.Linage is not null && advancingNamesMnemonic)) return true;
        data.Edition.Error(DiagnosticCatalog.IoStatementOperandRule, $"WRITE ADVANCING mnemonic-name on file '{file.DisplayName}', whose "
            + "file description entry contains a LINAGE clause ("
            + data.Edition.Edition.CiteRuleByChain("§2023:14.9.51.3 SR13", y2002: "§2002:14.8.47.2 SR13", y2014: "§2014:14.9.47.2 SR13") + ")");
        return false;
    }

    /// <summary>⛔ ISO §2023:8.8.4.2.1 — "A relation condition shall contain at least one reference to an operand that is not
    /// a literal" (the clause's closing unnumbered sentence; <c>cite.py</c> stamps it "13)"). A figurative
    /// constant is a literal (§2023:8.3.3.6 is a clause of §2023:8.3.3 Literals, and a symbolic-character is "a user-defined
    /// figurative constant", §2023:8.3.2.2.29), and so is a constant-name, whose effect "is as if literal-1 … were written
    /// where constant-name-1 is written" (§2023:13.10.4 GR1). So `IF 1 = 1`, `IF "A" = SPACE`, `IF ZERO = ZERO` and
    /// `PERFORM UNTIL 1 = 2` each compare two literals.
    /// <para>The rule is about a relation CONDITION, so it is asked where one is written
    /// (<c>RelationConditionBinder.WrittenRelational</c>: IF, PERFORM UNTIL, SEARCH WHEN, a boolean relation, an abbreviated
    /// relation's inserted subject, and an EVALUATE partial-expression, which §2023:14.9.13.3 SR8 treats "as though it were
    /// specified as condition-2"). It is NOT asked at <see cref="CheckRelationalOperands"/>, whose EVALUATE callers pair
    /// a selection subject with a selection object: §2023:14.9.13.3 SR10's Table 15 is the rule for which pairs are
    /// permitted, and it already refuses a literal object against a literal subject while permitting a range-expression
    /// against one.</para>
    /// <para>"A literal" is what the source WROTE: a function-identifier folded at bind time (a LENGTH fold) is a
    /// <see cref="BoundNumericLiteral"/> with <see cref="BoundNumericLiteral.FunctionValue"/> set and references a
    /// function, and an arithmetic expression of literals (<c>IF 1 + 1 = 2</c>) is an expression; neither is a
    /// literal. The severity is a WARNING at every edition (§2023:4.2.2: "This warning mechanism shall indicate violations
    /// of such rules"; docs/CONFORMANCE.md D-RELLITERAL follows GnuCOBOL, which warns), and the relation keeps the
    /// value it always had.</para>
    /// <para>⛔ BELOW COBOL-2002 THE REQUIREMENT IS THE 1985 ONE: §1985:VI.6.3.1.1 says "The relation
    /// condition must contain at least one reference to a variable", and an arithmetic expression of literals
    /// (<c>IF 2 * 2 = 4</c>) references no variable, so it is as much outside the text as <c>IF 1 = 2</c>. The edition
    /// asks <see cref="HasNoVariableReference"/> of both operands, warns COBOL7609 at its own citation (never the
    /// 2023 sentence, whose wording is the 2002 change to "an operand that is not a literal"), and the severity and the
    /// evaluation as written are D-RELLITERAL's, extended to the 1985 text.</para></summary>
    public void CheckRelationHasNonLiteralOperand(BoundOperand subject, BoundOperand obj)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.RelationOperandNotALiteral, data.Edition.DialectLevel))
        {
            if (HasNoVariableReference(subject) && HasNoVariableReference(obj))
                data.Edition.Warning(DiagnosticCatalog.RelationNoVariableReference,
                    "this relation condition references no variable — each operand is a literal, a figurative constant or an "
                    + "arithmetic expression of literals — and §1985:VI.6.3.1.1 requires that \"The relation condition must "
                    + "contain at least one reference to a variable\"; compare a data item; the relation is evaluated as written");
            return;
        }
        if (!IsWrittenLiteral(subject) || !IsWrittenLiteral(obj)) return;
        data.Edition.Warning(DiagnosticCatalog.RelationOperandsAllLiteral,
            "both operands of this relation condition are literals (a figurative constant, a symbolic-character and a "
            + $"constant-name are literals: {data.Edition.Edition.CiteFrom2002("§2002:8.3.1.2.5", "§2023:8.3.3.6", y2014: "§2014:8.3.1.2.5")}, "
            + $"{data.Edition.Edition.CiteFrom2002("§2002:8.3.1.1.1.28", "§2023:8.3.2.2.29", y2014: "§2014:8.3.1.1.1.28")}, "
            + $"{data.Edition.Edition.CiteFrom2002("§2002:13.9.3 GR1", "§2023:13.10.4 GR1", y2014: "§2014:13.10.3 GR1")}), and {EditionInfo.Designated(RelationOperandRuleCite)} requires that \"A "
            + "relation condition shall contain at least one reference to an operand that is not a literal\" — compare "
            + "a data item; the relation is evaluated as written");
    }

    /// <summary>The citation of the "at least one reference to an operand that is not a literal" sentence in the edition
    /// compiled (2002 onward; below it <see cref="CheckRelationHasNonLiteralOperand"/> asks the 1985 sentence): §2002:8.8.4.1.1,
    /// §2014:8.8.4.1.1 and §2023:8.8.4.2.1, each --checked.</summary>
    private string RelationOperandRuleCite
    {
        get
        {
            const string y2002 = "§2002:8.8.4.1.1";
            return data.Edition.Edition.Cite(y2002, "§2023:8.8.4.2.1", y2002, "§2014:8.8.4.1.1");
        }
    }

    /// <summary>The FORMAT clause's OPEN I-O rule by edition (no FORMAT clause in COBOL-85: its edition gate reads 2002).</summary>
    private string FormatOpenIoRule
    {
        get
        {
            const string y2002 = "ISO §2002:14.8.26.2 SR7";
            return data.Edition.Edition.Cite(y2002, "ISO §2023:14.9.27.3 SR9", y2002, "ISO §2014:14.9.26.2 SR7");
        }
    }

    /// <summary>⛔ THE ONE READING OF §1985:VI.6.3.1.5 — "Arithmetic-expression-1 must contain at least one reference to a
    /// variable" — for the sign condition <c>arithmetic-expression-1 IS [NOT] POSITIVE | NEGATIVE | ZERO</c> as written:
    /// a warning COBOL7610, below COBOL-2002 only, because the 2002 and 2023 texts of the sign condition
    /// state no such sentence. An EVALUATE selection subject spliced into a sign condition (§2023:14.9.13.3 SR5) is the
    /// EVALUATE's, not asked here (see <see cref="CheckRelationHasNonLiteralOperand"/>).</summary>
    public void CheckSignConditionHasVariable(BoundExpr expr)
    {
        using var atOperand = data.Edition.On(expr);
        if (DialectBehaviors.IsActive(DialectBehavior.RelationOperandNotALiteral, data.Edition.DialectLevel) || !IsLiteralOnly(expr)) return;
        data.Edition.Warning(DiagnosticCatalog.SignConditionNoVariableReference,
            "the arithmetic expression of this sign condition references no variable, and §1985:VI.6.3.1.5 requires that "
            + "\"Arithmetic-expression-1 must contain at least one reference to a variable\"; test a data item; the condition "
            + "is evaluated as written");
    }

    /// <summary>A relation operand that references no variable (§1985:VI.6.3.1.1): a literal as the source wrote it, or
    /// an arithmetic expression whose every leaf is one. A folded function value is a function's result, so it is not.</summary>
    private static bool HasNoVariableReference(BoundOperand o) =>
        IsWrittenLiteral(o) || o is BoundComputedOperand { FunctionValue: false } c && IsLiteralOnly(c.Expr);

    private static bool IsLiteralOnly(BoundExpr e) => e switch
    {
        BoundNumLiteral { FunctionValue: false } => true,
        BoundBinary b => IsLiteralOnly(b.Left) && IsLiteralOnly(b.Right),
        BoundNegate n => IsLiteralOnly(n.Operand),
        BoundPower p => IsLiteralOnly(p.Base) && IsLiteralOnly(p.Exp),
        _ => false,
    };

    /// <summary>A bound operand that is a literal as the source wrote it (see
    /// <see cref="CheckRelationHasNonLiteralOperand"/>): every literal and figurative shape the operand binder
    /// produces, a B-op-free boolean literal included, and never a bind-time-folded function value.</summary>
    private static bool IsWrittenLiteral(BoundOperand o) =>
        o is BoundStringLiteral or BoundAllLiteral or BoundFigurative or BoundNumericLiteral { FunctionValue: false }
            or BoundBoolOperand { Expr: BoundBoolLiteral };

    // ── The relational-operand SR checkpoint (ISO §2023:8.8.4.2.2 / §2023:8.8.4.2.3; lifted from ConditionBinder's
    //    CheckedRelational at P7 Step 10t/3 — the 10o deviation-(b) pure-lift discharged). ────────────────────

    /// <summary>The edition-invariant SR checks that ride the ONE <c>BoundRelational</c> checkpoint — reached
    /// by every relation (IF, EVALUATE pairings/ranges, PERFORM UNTIL, SEARCH WHEN, sole-operand conditions).
    /// A PURE emission check (no verdict — the caller always builds the node; the checks are side-effect
    /// diagnostics): class-boolean comparability (§2023:8.8.4.2.2 Format 2 — boolean operands compare only with a
    /// boolean or the figurative ZERO, equality only — COBOL5995, written nowhere else), and the strongly-typed-group rules
    /// (§2023:8.8.4.2.3 SR1: same type both sides — COBOL1533; SR4: a strong group with a boolean/object/pointer
    /// leaf is equality-only — COBOL1535 <c>strong-compare-ordering</c>), and the
    /// §2023:8.8.4.2.2 FORMAT 3 band (<see cref="CheckFormat3Relation"/>) — "a relation condition involving operands
    /// of class message-tag, object, or pointer is a message-tag-object-or-pointer-reference relation
    /// condition" (§2023:8.8.4.2.1), whose general format admits ONLY <c>IS [NOT] EQUAL TO</c> / <c>=</c> /
    /// <c>&lt;&gt;</c> and whose SR5 requires both operands to be of one of those three classes AND of the same
    /// CATEGORY (COBOL0868 for a relation naming class object, COBOL0869 otherwise).
    /// <para>⛔ THAT BAND IS WRITTEN HERE, NOT IN <c>RelationConditionBinder.BindComparison</c>'s relation arm: that arm is
    /// one caller of this checkpoint, not the checkpoint, so it would screen `IF P &gt;= Q` and say
    /// nothing about the SAME pair under EVALUATE, SEARCH WHEN, PERFORM UNTIL or an abbreviated relation.
    /// Measured: `EVALUATE WS-P WHEN WS-Q THRU WS-R` compiled clean and ordered raw addresses, and
    /// `EVALUATE WS-P WHEN WS-X` reached the BACKEND and failed as a raw C# CS1503. §2023:14.9.13.3 SR7a makes an
    /// EVALUATE pair's objects "valid operands for comparison … in accordance with 8.8.4.2", so every §2023:8.8.4.2
    /// rule is owed to it; the two-arm shape is fixed by moving the rule to the arm both sides share, never by
    /// copying it. It was also written TWICE there, once per class, which is why the two copies disagreed about
    /// the same category (only the object copy screened its operands' identity at all).</para></summary>
    public void CheckRelationalOperands(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        CheckFormat3Relation(left, op, right);
        // ISO §2023:8.3.3.6.3 SR3 — a multi-character ALL literal shall not be ASSOCIATED with a numeric or
        // numeric-edited item, and §2023:8.3.3.6.4 GR2's NOTE 1 names "compared with it" as an association. Asked of
        // the ONE predicate the MOVE edition pass asks (FigurativeAssociation), in either
        // operand order; this checkpoint is every relation's (IF / EVALUATE / PERFORM UNTIL / SEARCH WHEN).
        CheckFigurativeAssociation(left, right);
        CheckFigurativeAssociation(right, left);
        // ⛔ The class of an operand is asked of the ONE classifier (IntrinsicResultType.OperandCategory — total
        // over literals, fields, ref-mod views, groups, ALL literals, boolean expressions and COMPUTED operands),
        // never re-derived here: a local switch would have no arm for a
        // BoundComputedOperand wrapping a BOOLEAN-result intrinsic, so `IF FUNCTION BOOLEAN-OF-INTEGER(544, 6) =
        // B"100000"` — exactly the §2023:8.8.4.2.8 boolean comparison — would be rejected as a class mix, while the mirror
        // against an ALPHANUMERIC literal (illegal) would be accepted and evaluated. §2023:15.13.1 makes the function's type
        // boolean; §2023:15.2 GR2 its class and category; the classifier already knew.
        static bool IsBoolOperand(BoundOperand o) => IntrinsicResultType.OperandCategory(o) is PicCategory.Boolean;
        bool lb = IsBoolOperand(left), rb = IsBoolOperand(right);
        if (lb || rb)
        {
            // Asked of the §2023:8.5.2.1 Table-2 lattice's CANDIDATE set: an operand is boolean-compatible
            // when class boolean is among the classes it may present — ZERO is "one or more of the boolean character
            // '0'" (§2023:8.3.3.6.4 GR4), SPACE / QUOTE / HIGH-VALUE / LOW-VALUE are character values only (GR5–GR8), an
            // index data item is class index. The set is EMPTY only for "not statically decidable" (a recovery
            // profile, an operand whose binding already failed), which fails OPEN: the rule rejects
            // what it NAMES, never what the compiler could not classify. (A category reader
            // answers null for EVERY figurative and every PICTURE-less item, so `IF B1 = SPACE` and a boolean
            // against an index data item would pass as "undecidable".)
            static bool BoolCompatible(BoundOperand o) =>
                IntrinsicArgumentRules.CandidateClasses(o) is var set
                && (set.Length == 0 || Array.IndexOf(set, CobolClass.Boolean) >= 0);
            if (!(BoolCompatible(left) && BoolCompatible(right)))
                data.Edition.Error(DiagnosticCatalog.BooleanRelationForm, "a boolean operand may be compared only with another "
                    + $"boolean operand or the figurative constant ZERO ({data.Edition.Edition.CiteRuleFrom2002("§2002:8.8.4.1.1.1", "§2023:8.8.4.2.2", y2014: "§2014:8.8.4.1.1.1")}; "
                    + $"{data.Edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR2/SR3", "§2023:8.8.4.2.3 SR2/SR3", y2014: "§2014:8.8.4.1.1.2 SR2/SR3")} exclude class boolean from the general relation)");
            else if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual))
                data.Edition.Error(DiagnosticCatalog.BooleanRelationForm, "boolean operands compare for equality only — an ordering "
                    + $"relation is not defined for class boolean ({data.Edition.Edition.CiteRuleFrom2002("§2002:8.8.4.1.1.1 Format 2", "§2023:8.8.4.2.2 Format 2", y2014: "§2014:8.8.4.1.1.1 Format 2")})");
        }
        // §2023:8.8.4.2.3 SR1 (data-model D17): if either operand is a strongly-typed group, both shall be of the same
        // type (§2023:8.5.3.3). This is the ONE relation checkpoint, so it also covers EVALUATE pairings/ranges,
        // PERFORM UNTIL, and SEARCH WHEN. ⛔ The other operand shall be a strongly-typed group TOO: comparisons are
        // defined for "Two strongly-typed operands of the same type" (§2023:8.8.4.2.1 GR12; §2002:8.8.4.1.1 SR11), and
        // below COBOL-2023 a weakly-typed group can be of a strong group's type (§2002:8.5.3 p6 has no STRONG conjunct)
        // while it is an alphanumeric group, whose comparison with a strongly-typed one no entry of that list defines.
        DataItem? sl = left is BoundFieldOperand fl ? fl.Place.Item : null;
        DataItem? sr = right is BoundFieldOperand fr ? fr.Place.Item : null;
        if ((sl is { } && StrongTypeModel.IsStrongGroup(sl)) || (sr is { } && StrongTypeModel.IsStrongGroup(sr)))
        {
            if (sl is null || sr is null || !StrongTypeModel.IsStrongGroup(sl) || !StrongTypeModel.IsStrongGroup(sr)
                || !StrongTypeModel.SameType(sl, sr, data.Edition.Edition))
                data.Edition.Error(DiagnosticCatalog.StrongCompareMismatch, "a strongly-typed group may be compared only with a "
                    + "strongly-typed group of the same type (ISO " + data.Edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR1", "§2023:8.8.4.2.3 SR1", y2014: "§2014:8.8.4.1.1.2 SR1") + " / " + data.Edition.Edition.CiteFrom2002("§2002:8.5.3.2", "§2023:8.5.3.3", y2014: "§2014:8.5.3.2") + ")");
            // §2023:8.8.4.2.3 SR4: "Strongly-typed group items that contain elementary items of class boolean,
            // message-tag, object, or pointer, may be compared only for equality or inequality" — an ordering
            // relation on such a group is a syntax error. Every other same-type ordering is LEGAL and is compared
            // element by element (§2023:8.8.4.2.12 — RelationConditionBinder.CheckedRelational lowers it).
            else if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual) && (ContainsNonOrderableLeaf(sl) || ContainsNonOrderableLeaf(sr)))
                data.Edition.Error(DiagnosticCatalog.StrongCompareOrdering, "a strongly-typed group containing a "
                    + data.Edition.Edition.Choose("boolean, pointer, or object-reference", "boolean, message-tag, object, or pointer",
                        y2002: "boolean, pointer, or object-reference", y2014: "boolean, pointer, or object-reference") + " element may be compared only for equality or inequality "
                    + "(ISO " + data.Edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR4", "§2023:8.8.4.2.3 SR4", y2014: "§2014:8.8.4.1.1.2 SR4") + " — no ordering relation is defined for such a group)");
        }
        // ISO §2023:8.5.1.12.1: a variable-length group "may not undergo a comparison … unless the other
        // operand is a compatible group" — asked of the ONE pair classifier the relation's construction also asks,
        // and of the ONE §2023:8.5.1.12.1 reader the MOVE asks (VariableLengthCompatibility.PairRefusal). A strongly-typed
        // pair is not asked: §2023:8.8.4.2.12 compares it element by element (SR1 above already required one type).
        else if (RelationPair.Classify(left, right, data.Edition.Edition) is RelationPairShape.VariableLengthGroup)
        {
            using var atOther = data.Edition.On(MoveTable16.OperandItem(left) is { } first && VariableLengthCompatibility.IsVariableLength(first) ? right : left);
            if (VariableLengthCompatibility.PairRefusal(MoveTable16.OperandItem(left), MoveTable16.OperandItem(right), "first", "second",
                    "may be compared only with a compatible GROUP", data.Edition.Edition) is { } why)
                data.Edition.Error(DiagnosticCatalog.VariableLengthGroupComparison, why);
        }
        // Every other pair is a GENERAL relation (or a boolean / Format 3 one, which the table answers "not mine"):
        // §2023:8.8.4.2.1's closed "Comparisons are defined for the following:" list, asked of the ONE table.
        else CheckGeneralRelationComparability(left, right);
    }

    /// <summary>⛔ §2023:8.8.4.2.1's "Comparisons are defined for the following:" over the general relation, asked of the
    /// ONE table (<see cref="RelationComparability"/>) at the ONE relation checkpoint — so IF,
    /// EVALUATE subject/object pairs and ranges, PERFORM UNTIL, SEARCH WHEN and abbreviated relations inherit it.
    /// <list type="bullet">
    /// <item>§2023:8.8.4.2.13's index pairs are an unconditional error: "Relation tests may be made only between" its
    /// three pairs, and a pair outside them has no comparison to fall back on — an index-name against an
    /// alphanumeric operand is refused at compile time, never an aborted run unit ("computed expression in a string context").</item>
    /// <item>§2023:8.8.4.2.5's numeric operand of item 6 is an error with the leniency dialect-gated — the DA6
    /// disposition (<c>IntrinsicArgumentRules</c>' remarks): §2023:4.2.2's "This warning mechanism shall indicate
    /// violations of such rules" obliges the flag, and the character comparison of the value's text that
    /// --permissive keeps is what the compiler has always evaluated for the pair.</item>
    /// </list></summary>
    private void CheckGeneralRelationComparability(BoundOperand left, BoundOperand right)
    {
        switch (RelationComparability.Breach(left, right))
        {
            case RelationComparabilityBreach.IndexPair:
                data.Edition.Error(DiagnosticCatalog.RelationIndexPair, "an index-name or index data item is compared "
                    + "with an operand " + data.Edition.Edition.CiteRule("§1985:VI.6.3.1.1.3", "§2023:8.8.4.2.13", "§2002:8.8.4.1.1.10", "§2014:8.8.4.1.1.10")
                    + " does not pair it with — \"Relation tests may be made only "
                    + "between\" two index-names, an index-name and a numeric data item or numeric literal, or an index "
                    + "data item and an index-name or another index data item");
                break;
            case RelationComparabilityBreach.NumericAgainstCharacter when data.Edition.Permissive:
                data.Edition.Warning(DiagnosticCatalog.RelationNumericNotInteger, "a numeric operand that is not an "
                    + "integer literal or an integer numeric data item of usage display or national is compared with a "
                    + $"character operand ({data.Edition.Edition.CiteRule("§1985:VI.6.3.1.1.2", "§2023:8.8.4.2.5", y2002: "§2002:8.8.4.1.1.4", y2014: "§2014:8.8.4.1.1.4")}) — accepted under --permissive as the character comparison of "
                    + "its value's text");
                break;
            case RelationComparabilityBreach.NumericAgainstCharacter:
                data.Edition.Error(DiagnosticCatalog.RelationNumericNotInteger, "a numeric operand compared with an operand of class "
                    + data.Edition.Edition.Choose("alphanumeric or alphabetic", "alphanumeric, alphabetic or national") + " shall be "
                    // At COBOL-85 the words are the rule's own (quoted beside its citation below), never 2023's in quotation marks.
                    + data.Edition.Edition.Cite("an integer literal or an integer numeric data item of usage display",
                        NumericIntegerAgainstCharacterWords, y2002: NumericIntegerAgainstCharacterWords, y2014: NumericIntegerAgainstCharacterWords)
                    + " ("
                    + data.Edition.Edition.Cite(
                        "§1985:VI.6.3.1.1.2: \"If one of the operands is specified as numeric, it must be an integer data item or an integer literal\", "
                        + "and \"Numeric and nonnumeric operands may be compared only when their usage is the same\") — a non-integer, "
                        + $"COMPUTATIONAL{data.Edition.Edition.Choose("", ", packed or floating-point")} operand has no defined comparison with it",
                        "ISO §2023:8.8.4.2.5; §2023:8.8.4.2.1 GR6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2023:15.2 states no usage for the item such a function returns) has no defined comparison with it",
                        "ISO §2002:8.8.4.1.1.4; §2002:8.8.4.1.1 SR6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2002:15.1 states no usage for the item such a function returns) has no defined comparison with it",
                        "ISO §2014:8.8.4.1.1.4; §2014:8.8.4.1.1 item 6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2014:15.2 states no usage for the item such a function returns) has no defined comparison with it"));
                break;
        }
    }


    /// <summary>The words of §2023:8.8.4.2.5, which §2002:8.8.4.1.1.4 and §2014:8.8.4.1.1.4 print alike.</summary>
    private const string NumericIntegerAgainstCharacterWords = "\"an integer literal or an integer numeric data item of usage display or national\"";

    /// <summary>§2023:8.3.3.6.3 SR3 over one side of a relation: <paramref name="figurative"/> compared with the DATA
    /// ITEM <paramref name="other"/> names — an elementary item's own category (a reference-modified view is
    /// operated upon as alphanumeric, §2023:8.4.3.3.4 GR2, and a group is never numeric, §2023:8.5.2.1, so neither is SR3's).</summary>
    private void CheckFigurativeAssociation(BoundOperand figurative, BoundOperand other)
    {
        if (!FigurativeAssociation.IsMultiCharacterAll(figurative)
            || other is not BoundFieldOperand { Place: var place } || place is RefModPlace || place.Item.IsGroup) return;
        FigurativeAssociation.GateSr3(data.Edition.Edition, data.Edition.Sink, figurative, place.Item.Pic?.Category,
            $"a comparison of ALL \"{((BoundAllLiteral)figurative).Literal}\" with {place.Item.DisplayName}");
    }

    /// <summary>⛔ THE ONE §2023:8.8.4.2.2 FORMAT 3 SCREEN — the "message-tag-object-or-pointer-reference relation
    /// condition" ISO §2023:8.8.4.2.1 names: "a relation condition involving operands of class message-tag, object,
    /// or pointer is a message-tag-object-or-pointer-reference relation condition". Two rules, over one pair:
    /// <list type="number">
    /// <item>the Format 3 general format prints only <c>IS [NOT] EQUAL TO</c> / <c>IS [NOT] =</c> / <c>IS
    /// &lt;&gt;</c> — no ordering operator is written in it at all, so an ordering relation on such an operand
    /// is a format violation;</item>
    /// <item>§2023:8.8.4.2.3 SR5 — "Identifier-3 and identifier-4 shall reference data items of class message-tag,
    /// object, or pointer, and shall be of the same category", which §2023:8.8.4.2.1 GR11 states a second way for
    /// the pointer class ("Two operands of class pointer where each operand is of the same category").</item>
    /// </list>
    /// <para>⛔ ONE SCREEN OVER ALL THREE CLASSES, because the standard writes ONE format and ONE syntax rule
    /// over all three. Separate object and pointer blocks would leave a hole at every
    /// difference between them: message-tag would have no half of its own, and neither would ask SR5's "same CATEGORY", so a
    /// data-pointer compared to a program-pointer — two categories §2023:8.8.4.2.1 GR11 keeps apart — would be accepted. The
    /// pointer test is not <c>Pic?.Category == PicCategory.Pointer</c>, which is one of the THREE categories Table 2 gathers into
    /// class pointer: a program-pointer or function-pointer operand would answer "not a pointer" and leave the
    /// whole band silent.</para>
    /// <para>The figurative NULL rides on either side and in either class: §2023:8.4.3.10.1 makes it "a predefined
    /// address of class pointer or a predefined content of class message-tag", §2023:8.4.3.9 makes the object
    /// spelling "class object and category object reference", and §2023:8.4.3.10.3 SR1a admits it "in a
    /// pointer-or-object-reference relation condition" by name. It has no category of its own, so it is exempt
    /// from SR5's same-category test as well.</para></summary>
    private void CheckFormat3Relation(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        // ⛔ CLASS IS ASKED OF THE ONE ISO §2023:8.5.2.1 TABLE-2 LATTICE (IntrinsicArgumentRules), never of a local
        // `Pic?.Category == …` test. That local test is what the two old copies used, and it is one of the
        // THREE categories Table 2 gathers into class pointer — so a PROGRAM-POINTER or FUNCTION-POINTER
        // operand answered "not a pointer" and the whole band stayed silent on it. The lattice also folds a
        // bit / national GROUP onto its §2023:13.18.29.4 as-if picture and reports an INDEX item as class index
        // rather than its storage category, neither of which raw `Pic` could see.
        static bool IsFormat3(CobolClass? c) => c is CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer;
        static bool IsNull(BoundOperand o) => o is BoundPredefinedNull;
        // NULL's class opposite `other`: the other side's Format-3 class, class pointer opposite any other decidable
        // operand, and "undecidable" (abstain) opposite an operand whose binding already failed.
        static CobolClass? NullReading(BoundOperand o, BoundOperand other) =>
            !IsNull(o) ? IntrinsicArgumentRules.ClassOf(o)
            : IntrinsicArgumentRules.CandidateClasses(other) switch
            {
                [] => null,
                [var oc] when IsFormat3(oc) => oc,
                _ => CobolClass.Pointer,
            };
        // ⚠ NULL HAS NO CLASS OF ITS OWN IN A RELATION. §2023:8.4.3.10.3 SR1 selects its reading from "the
        // associated data item's class" (a) pointer, b) message-tag) and §2023:8.4.3.9 gives the object spelling
        // class object, so in a relation it takes the OTHER operand's class. The lattice reports it as class
        // POINTER — the right answer for every class-CLOSED operand slot it is asked about, and the wrong one
        // here, where `IF an-object-reference = NULL` is the relation §2023:8.4.3.10.3 SR1a admits by name.
        // ⛔ …BUT ONLY OPPOSITE A FORMAT-3 OPERAND. Taking the other side's class UNCONDITIONALLY
        // gave NULL class alphanumeric opposite an alphanumeric item and class numeric opposite a numeric one, so
        // `IF X = NULL` / `IF N = NULL` made neither side Format 3, left the band silent, and ran NULL as LOW-VALUE.
        // §2023:8.4.3.10.3 SR1a admits NULL only "in a pointer-or-object-reference relation condition"; opposite
        // anything else it keeps the class the lattice gives it — pointer — and SR5 below refuses the pair.
        // NULL opposite NULL: §2023:8.4.3.10.3 SR1 — "This item may be used only in the following cases, depending upon
        // the associated data item's class" — and neither operand is a data item for NULL to be associated with, so
        // no case applies; it is the ONE SR1 refusal, COBOL2576. The pair must stop here: no
        // renderer reads NULL, because every admitted slot compares it against the class of its other operand.
        if (IsNull(left) && IsNull(right))
        {
            PredefinedNullRule.Report(data.Edition, "a relation comparing NULL with NULL, which has no data-item operand "
                + "for NULL to be associated with (SR1 admits it only \"depending upon the associated data item's "
                + $"class\") — compare {data.Edition.Edition.Choose("a pointer or object-reference", "a pointer, object-reference or message-tag", y2002: "a pointer or object-reference", y2014: "a pointer or object-reference")} data item with NULL —");
            return;
        }
        var lc = NullReading(left, right);
        var rc = NullReading(right, left);
        if (!IsFormat3(lc) && !IsFormat3(rc)) return;   // a general-relation or boolean condition — not this band
        // COBOL0868 is the object-reference band, COBOL0869 the pointer/address one (whose descriptor
        // names object references and message tags too); a relation that mentions class object reports under 0868.
        bool obj = lc is CobolClass.Object || rc is CobolClass.Object;
        string code = obj ? DiagnosticCatalog.ObjectRelationShape.Code : DiagnosticCatalog.PointerOperandShape.Code;
        string band = obj ? "an object-reference"
            : lc is CobolClass.MessageTag || rc is CobolClass.MessageTag ? "a message-tag" : "a data-pointer";
        if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual))
        {
            data.Edition.Error(code, $"{band} relation admits only [NOT] EQUAL / '=' / '<>' — "
                + data.Edition.Edition.CiteRule("§2023:8.8.4.2.2 Format 3", "§2023:8.8.4.2.2 Format 3", y2002: "§2002:8.8.4.1.1.1 Format 3", y2014: "§2014:8.8.4.1.1.1 Format 3")
                + data.Edition.Edition.Choose(" (message-tag-object-or-pointer-reference)", " (message-tag-object-or-pointer-reference)",
                    y2002: " (pointer-or-object-reference)", y2014: " (pointer-or-object-reference)")
                + " prints no ordering operator, and no ordering is defined for a reference or an address");
            return;   // ONE diagnostic per written relation: the operand rule below is about the same pair
        }
        // §2023:8.8.4.2.3 SR5's two halves, asked of the pair. An operand whose class is not statically decidable
        // (an already-reported error node, a figurative whose class the context picks) abstains rather than
        // drawing a second diagnostic about something the binder has already spoken about.
        // ⛔ A FIGURATIVE CONSTANT IS DECIDED, NOT UNDECIDABLE: its class set (§2023:8.3.3.6.4) holds
        // no Format 3 class, and identifier-3 / identifier-4 are data items, with NULL the one predefined operand
        // (§2023:8.4.3.10.3 SR1), so `IF T = SPACE` against a message tag, pointer or object is the SR5 violation. ClassOf
        // answers null for its plural set, so the figurative is decided here and not by its class.
        static bool Decided(BoundOperand o, CobolClass? c) => c is not null || o is BoundFigurative or BoundAllLiteral;
        if (!IsFormat3(lc) || !IsFormat3(rc))
        {
            if (Decided(left, lc) && Decided(right, rc))
                data.Edition.Error(code, $"both operands of {band} relation shall be of class "
                    + data.Edition.Edition.Choose("message-tag, object or pointer", "message-tag, object or pointer", y2002: "pointer or object", y2014: "pointer or object")
                    + " — a data item of one of those classes, or the predefined NULL "
                    + $"({data.Edition.Edition.CiteRuleByChain("§2023:8.8.4.2.3 SR5", y2002: "§2002:8.8.4.1.1.2 SR5", y2014: "§2014:8.8.4.1.1.2 SR5")}; "
                    + data.Edition.Edition.CiteByChain("§2023:8.4.3.10.3 SR1", y2002: "§2002:8.4.2.10.2 SR1", y2014: "§2014:8.4.2.10.2 SR1") + ")");
            return;
        }
        // "… and shall be of the same category" — the three pointer CATEGORIES are ONE class (Table 2) but SR5
        // keeps them apart, and §2023:8.8.4.2.1 GR11 says the same in the comparison-defined list ("Two operands
        // of class pointer where each operand is of the same category"). NULL is exempt: it is a predefined
        // address, not an identifier-3/identifier-4, and has no category of its own.
        if (IsNull(left) || IsNull(right)) return;
        if (lc != rc || (IntrinsicResultType.OperandCategory(left) is { } lcat
                         && IntrinsicResultType.OperandCategory(right) is { } rcat && lcat != rcat))
            data.Edition.Error(code, $"the two operands of {band} relation are not of the same category "
                + $"({data.Edition.Edition.CiteRuleByChain("§2023:8.8.4.2.3 SR5", y2002: "§2002:8.8.4.1.1.2 SR5", y2014: "§2014:8.8.4.1.1.2 SR5")} — \"Identifier-3 and identifier-4 shall reference data items of class "
                + data.Edition.Edition.Choose("message-tag, object, or pointer, and shall be of the same category", "message-tag, object, or pointer, and shall be of the same category",
                    y2002: "pointer or object, and both shall be of the same category", y2014: "pointer or object, and both shall be of the same category")
                + $"\"; {data.Edition.Edition.Cite("§2023:8.8.4.2.1 GR11", "§2023:8.8.4.2.1 GR11", y2002: "§2002:8.8.4.1.1 SR10", y2014: "§2014:8.8.4.1.1 item 10")} "
                + "defines the pointer comparison only \"where each operand is of the same category\")");
    }

    /// <summary>True when a group (or elementary) item has any elementary item of a CLASS §2023:8.8.4.2.3 SR4 names —
    /// boolean, message-tag, object or pointer — which makes a strongly-typed group comparable only for equality.
    /// ⛔ THE CLASS IS ASKED OF THE ONE §2023:8.5.2.1 TABLE-2 LATTICE (<see cref="IntrinsicArgumentRules.ClassOfItem"/>),
    /// never of a local category list: a list naming only the CATEGORIES
    /// boolean, object-reference and data-pointer would miss PROGRAM-POINTER and FUNCTION-POINTER, the other
    /// two categories Table 2 gathers into class pointer, and `IF T1 &gt; T2` over a strong group with a
    /// program-pointer leaf would compile clean. Class message-tag is a lattice member.</summary>
    private static bool ContainsNonOrderableLeaf(DataItem item)
    {
        if (item.IsElementary)
            return IntrinsicArgumentRules.ClassOfItem(item) is CobolClass.Boolean or CobolClass.MessageTag
                or CobolClass.Object or CobolClass.Pointer;
        foreach (var c in item.Children)
            if (ContainsNonOrderableLeaf(c)) return true;
        return false;
    }
}
