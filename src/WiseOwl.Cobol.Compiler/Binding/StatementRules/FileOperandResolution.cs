// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using Core = CobolParserCore;

/// <summary>The one resolution of a statement's file-name and record-name operands to a <see cref="FileModel"/>, with the screens every
/// statement that names a file owes: the operand's written shape, the report file (§2023:13.4.5.3 SR9) and the linkage items the
/// file's own clauses name. One instance per unit: it reports the implicit linkage operands of a file once.</summary>
internal sealed class FileOperandResolution(DataBinder data)
{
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
    /// INPUT / I-O half is <see cref="OpenRules.CheckOpenModeForFile"/>'s). Every other statement resolving a file-name is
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
}
