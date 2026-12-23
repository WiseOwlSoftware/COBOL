// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing; // IntegerLiteralParts.Digits

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The I-O-CONTROL paragraph (ISO §2023:12.4.6): the SAME clause's membership model, its syntax rules
/// (§2023:12.4.6.4.3 SR2-SR10) and the record-area sharing it links (§2023:12.4.6.4.4 GR2). A partial of
/// <see cref="FileControlBinder"/>: the paragraph is the input-output section's second half (§2023:12.4), bound against the
/// files the FILE-CONTROL paragraph declared.
/// </summary>
public sealed partial class FileControlBinder
{
    /// <summary>Bind the I-O-CONTROL paragraph (ISO §2023:12.4.6). A record-area SAME clause (Format 2) makes the listed
    /// files "share a memory area for processing the current logical record … equivalent to an implicit redefinition
    /// of the area with records aligned on the leftmost byte position" (§2023:12.4.6.4.4 GR2) — modeled by chaining each
    /// listed file's FIRST record as a synthesized REDEFINES of the first LISTED file's first record, exactly the
    /// multi-01-under-one-FD mechanism (the singular-pattern rule): the tier machinery then aliases every record of
    /// every listed file over ONE backing, and READ/WRITE/RELEASE image distribution gives the
    /// record-of-the-most-recently-read-file semantics for free. A sort/merge file may appear in a record-area
    /// clause (SR6 — ST131A's <c>READ FILE3</c> then <c>RELEASE S3</c> with no FROM relies on it). The file-area
    /// (Format 1) and sort-merge-area (Format 3) formats are storage-economy permissions (GR1/GR4 — shared/reusable
    /// ALLOCATION plus open-mode constraints on the program, nothing a typed-native runtime must alias) — bound as
    /// conformant no-ops; MULTIPLE FILE TAPE is obsolete and parsed-and-ignored (grammar note) once
    /// <see cref="ScreenMultipleFileClause"/> has resolved its file list, and so is the
    /// X3.23-1985 RERUN clause (deleted by ISO 2002, 0902-gated ≥2002 by the version-conformance pass, VCR Table 7 row 7.15):
    /// its integer-1 RECORDS form is the one form provided, recorded on the file by <see cref="ScreenRerunClauses"/> for the
    /// connector to write (§1985:VII.2.12.4 GR2d), after it has asked the clause's format and its five syntax
    /// rules, after the whole paragraph because SR4 and SR5 compare its clauses —
    /// both skip SAME's screens through a <c>continue</c> below by design. The APPLY COMMIT clause (§2023:12.4.6.3) is the one
    /// other arm that is not a no-op here: <see cref="BindApplyCommitClause"/>.
    /// EVERY SAME format also records its MEMBERSHIP on its files
    /// (<see cref="FileModel.SameClauses"/>), which the SORT and MERGE statements read for
    /// §2023:14.9.40.3 SR10 / §2023:14.9.24.3 SR11 (<c>SortMergePhraseBinder.ScreenSameClauses</c>). The clause's OWN syntax rules —
    /// the arity its format prints and §2023:12.4.6.4.3 SR2, SR3 and SR5-SR10 — are <see cref="ScreenSameOperands"/> and
    /// <see cref="ScreenSameClauses"/>.</summary>
    internal void BindIoControl(Core.ProgramUnitContext program)
    {
        var io = program.environmentDivision()?.inputOutputSection()?.ioControlParagraph();
        if (io is null) return;
        _containedPrograms = program.nestedProgram();
        var sites = new List<SameSite>();
        var reruns = new List<Core.RerunClauseContext>();
        foreach (var clause in io.ioControlClause())
        {
            using var _ = Edition.At(clause);
            if (clause.applyCommitClause() is { } apply)
            {
                BindApplyCommitClause(apply);
                continue;
            }
            if (clause.multipleFileClause() is { } multiple)
            {
                ScreenMultipleFileClause(multiple);
                continue;
            }
            if (clause.rerunClause() is { } rerun)
            {
                reruns.Add(rerun);
                continue;
            }
            if (clause.sameClause() is not { } same) continue;
            // ⛔ EVERY SAME FORMAT IS RECORDED ON ITS FILES: the clause's membership is what
            // §2023:14.9.40.3 SR10 and §2023:14.9.24.3 SR11 ask the SORT and MERGE statements about — "No pair of file-names in
            // the same SORT statement may be specified in the same SAME SORT AREA or SAME SORT-MERGE AREA clause" —
            // and until then only the RECORD AREA format was modelled (as a peer list), so those rules had nothing to read.
            // §2023:12.4.6.4.3 SR1: SORT and SORT-MERGE are equivalent — ONE format, the written words kept for messages.
            var kind = same.RECORD() is not null ? SameClauseKind.RecordArea
                : same.SORT_MERGE() is not null || same.SORT() is not null ? SameClauseKind.SortMergeArea
                : SameClauseKind.Area;
            string written = "SAME" + (same.RECORD() is not null ? " RECORD" : same.SORT_MERGE() is not null ? " SORT-MERGE"
                : same.SORT() is not null ? " SORT" : "") + " AREA";
            var (members, complete) = ScreenSameOperands(same, written);
            var recorded = new SameClause(kind, members, written);
            foreach (var m in members) m.SameClauses.Add(recorded);
            sites.Add(new SameSite(same, recorded, complete));
        }
        ScreenSameClauses(sites);
        ScreenRerunClauses(reruns);
        // §2023:12.4.6.4.3 SR11 — asked after the WHOLE paragraph, because an APPLY COMMIT clause may follow the SAME
        // clause it constrains. One clause mixing the two kinds is one violation, reported at the clause.
        foreach (var site in sites)
            if (site.Clause.Members.FirstOrDefault(f => f.SubjectToApplyCommit) is { } subject
                && site.Clause.Members.FirstOrDefault(f => !f.SubjectToApplyCommit) is { } other)
            {
                using var _ = Edition.At(site.Ctx);
                ScreenApplyCommitSubject(subject, true,
                    $"{site.Clause.Written} naming '{subject.DisplayName}' and '{other.DisplayName}'",
                    "ISO §2023:12.4.6.4.3 SR11: \"A file or record area that is subject to an APPLY COMMIT clause shall not be "
                    + "specified with another file or record area that is not subject to an APPLY COMMIT clause\"");
            }
        // The record-area clauses' storage is linked with the FD's records, after composition (LinkRecordAreas).
    }

    /// <summary>The X3.23-1985 MULTIPLE FILE TAPE clause against its general format (§1985:VII.2.11.2; the clause prints
    /// no syntax rules) and its file-name references. Each file-name resolves to a file; the file
    /// list, <c>{file-name [POSITION integer]} …</c>, is not optional, so <c>MULTIPLE FILE TAPE.</c> and
    /// <c>MULTIPLE FILE TAPE CONTAINS.</c> are refused here. The grammar keeps the list (and CONTAINS) optional on
    /// purpose: a required list would send the bare clause to the I-O-CONTROL error production, whose COBOL1970 ("not
    /// a clause") is false, and would lose the clause's COBOL0902 from 2002 on. Asked at every edition: the clause is
    /// otherwise a null facility (a reel-sharing description has nothing to do on disk storage) once it has recorded its
    /// membership on its files (<see cref="FileModel.MultipleFileReels"/>) for the rules that read it.</summary>
    private void ScreenMultipleFileClause(Core.MultipleFileClauseContext multiple)
    {
        // Each file-name-1 is a reference to a file (§1985:VII.2.11.3 GR1 names the files "used in the object program"),
        // so it resolves like every other file-name: `MULTIPLE FILE TAPE CONTAINS NOSUCH` is refused rather than compiled clean.
        var onReel = new List<FileModel>();
        foreach (var entry in multiple.multipleFileTapeEntry())
            if (entry.fileName() is { } name && ResolveIoControlFile(name, "the MULTIPLE FILE clause") is { } file
                && !onReel.Contains(file))
                onReel.Add(file);
        // ⛔ The clause is the source program's statement that these files share a reel (§1985:VII.2.11.3 GR1), and the
        // statements that read it are fully supported elements: OPEN's SR2 and GR20 d, MERGE's SR6. The
        // hardware exemption (§1985:I.1.5.2.5.1) excuses the clause's FUNCTION (a reel on disk storage), not those rules.
        var reel = new MultipleFileReel(onReel);
        foreach (var file in onReel) file.MultipleFileReels.Add(reel);
        if (multiple.multipleFileTapeEntry().Length > 0) return;
        Edition.Error(DiagnosticCatalog.MultipleFileNamesNoFile,
            "the MULTIPLE FILE clause names no file: its format is MULTIPLE FILE [TAPE] [CONTAINS] "
            + "{file-name [POSITION integer]} ..., so at least one file-name is required (§1985:VII.2.11.2)");
    }

    /// <summary>The file a file-name operand of an obsolete I-O-CONTROL clause (RERUN, MULTIPLE FILE) references, or null
    /// after reporting COBOL1639: the clause is otherwise ignored, so this is the one place its file-names are resolved
    /// (§1985:IV.4.3.8: "a statement in a COBOL program must contain a reference which uniquely identifies that
    /// resource"). Visible files are searched, a containing program's GLOBAL file included, as every file-name reference is.</summary>
    private FileModel? ResolveIoControlFile(Core.FileNameContext name, string clause)
    {
        string word = name.GetText();
        if (_host.Symbols.IdentifyFile(name, report: true) is { } file) return file;
        using var _ = Edition.At(name);
        var hider = _host.Symbols.Declared.FileNameHiddenBy(word);   // §1985:X.1.3.8.2 GR3a
        Edition.Error(DiagnosticCatalog.UndefinedReference,
            $"{clause} names '{word}', which is not defined as a file: "
            + (hider is null
                ? "no SELECT clause of this program gives that name"
                : NameResolution.HidingClause(hider.Value, word, "file-name", Edition.Edition))
            + ", so the reference identifies no resource (§1985:IV.4.3.8: \"a statement in a COBOL program must contain a reference "
            + "which uniquely identifies that resource\")");
        return null;
    }

    /// <summary>"Sequentially organized" for RERUN SR1 and SR2 (§1985:VII.2.12.3). A sort-merge file has no organization at
    /// all: its file control entry admits only ASSIGN (§1985:XI.2.3.3 SR2), so <see cref="FileModel.IsSequential"/>'s
    /// default of Sequential on an SD is not an organization the program chose.</summary>
    private static bool IsSequentiallyOrganized(FileModel file) => file.IsSequential && !file.IsSortMerge;

    /// <summary>⛔ THE RERUN CLAUSE'S ONE FUNCTION (§1985:VII.2.12.4 GR1 b, GR2 d): the integer-1 RECORDS form
    /// with implementor-name-1 in its ON phrase, recorded on file-name-2 for the connector to write the rerun information
    /// "whenever integer-1 records of file-name-2 have been processed". The one form of GR2's seven this processor provides
    /// (GR2: "The implementor must provide at least one"), for a file of any organization or access (GR2 d: "File-name-2 may
    /// be either an input or output file with any organization or access"); the others are accepted, their syntax rules
    /// asked, and write nothing (docs/CONFORMANCE.md §7). An integer-1 of zero marks no rerun point (no count of records
    /// processed is zero after a record), and one beyond <see cref="long"/> never marks one in a run unit's life, so the
    /// clause is recorded with the largest count.</summary>
    private static void RecordRerunRecords(FileModel counted, string device, string integer)
    {
        long every = long.TryParse(integer, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var n)
            ? n : long.MaxValue;
        if (every > 0) counted.RerunRecords = new RerunRecordsClause(device, every);
    }

    /// <summary>The X3.23-1985 RERUN clauses of one I-O-CONTROL paragraph against the clause's general format
    /// (§1985:VII.2.12.2) and its five syntax rules (§1985:VII.2.12.3). The Relative and Indexed
    /// I-O modules print a subset of the format and point here (§1985:VIII.2.6.3 GR1, §1985:IX.2.8.3 GR1). Asked at every
    /// edition, as <see cref="ScreenMultipleFileClause"/> is: from 2002 the clause is also COBOL0902 (removed), and under
    /// <c>--permissive</c> it is accepted with a warning, so its rules still hold. The clause is provided only in its integer-1 RECORDS form (<see cref="RecordRerunRecords"/>; §1985:VII.2.12.4 GR2 asks for
    /// "at least one" form): the other forms are accepted and write nothing.
    /// <list type="bullet">
    /// <item>The format: <c>OF file-name-2</c>, outside brackets, follows both the END OF REEL/UNIT and the RECORDS
    /// phrases, so <c>RERUN ON X EVERY 100 RECORDS.</c> is refused (COBOL6496); the grammar keeps the file optional on
    /// that arm only so the refusal names the rule instead of a bare "unexpected '.'".</item>
    /// <item>ON names file-name-1 when the word names a file, implementor-name-1 otherwise (an implementor-name is a
    /// system-name, never a file-name). SR1: file-name-1 is sequentially organized; SR2: so is the file-name-2 of an END
    /// OF REEL/UNIT phrase (COBOL6529).</item>
    /// <item>SR3: the RECORDS and CLOCK-UNITS phrases need implementor-name-1; GR2's forms f and g, the only ones with a
    /// condition-name-1 phrase, both write an ON phrase (COBOL6530). Condition-name-1 is a switch-status condition-name
    /// of SPECIAL-NAMES (GR2 f, g: "the associated switch must be defined in the SPECIAL-NAMES paragraph").</item>
    /// <item>SR4 a/b and SR5, across the paragraph: no file-name-2 twice among the RECORDS phrases, nor among the END
    /// OF REEL/UNIT phrases, and one CLOCK-UNITS phrase (COBOL6531).</item>
    /// </list></summary>
    private void ScreenRerunClauses(IReadOnlyList<Core.RerunClauseContext> reruns)
    {
        var recordsFiles = new HashSet<FileModel>();
        var reelFiles = new HashSet<FileModel>();
        bool clockUnitsSeen = false;
        foreach (var rerun in reruns)
        {
            using var _ = Edition.At(rerun);
            var on = rerun.cobolWord();
            FileModel? onFile = null;
            if (on is not null && _host.Symbols.IdentifyFile(on, report: true) is { } named)
            {
                onFile = named;
                if (!IsSequentiallyOrganized(named))
                    using (Edition.At(on))
                        Edition.Error(DiagnosticCatalog.RerunFileNotSequential,
                            $"the RERUN clause's ON phrase names '{named.DisplayName}', whose organization is {named.OrganizationFace(Edition.Edition)} "
                            + "(§1985:VII.2.12.3 SR1: \"File-name-1 must be a sequentially organized file.\")");
            }
            if (rerun.rerunEvery() is not { } every) continue;
            if (every.REEL() is not null || every.UNIT() is not null)
            {
                // The grammar requires the file on this arm; a parse that recovered without it has already been reported.
                if (every.fileName() is not { } reelName || ResolveIoControlFile(reelName, "the RERUN clause") is not { } reel)
                    continue;
                if (!IsSequentiallyOrganized(reel))
                    Edition.Error(DiagnosticCatalog.RerunFileNotSequential,
                        $"the RERUN clause's END OF {(every.REEL() is not null ? "REEL" : "UNIT")} phrase names '{reel.DisplayName}', "
                        + $"whose organization is {reel.OrganizationFace(Edition.Edition)} (§1985:VII.2.12.3 SR2: \"The END OF REEL/UNIT phrase "
                        + "may only be used if file-name-2 is a sequentially organized file.\")");
                if (!reelFiles.Add(reel))
                    Edition.Error(DiagnosticCatalog.RerunPhraseRepeated,
                        $"a second RERUN clause's END OF REEL or END OF UNIT phrase names '{reel.DisplayName}' (§1985:VII.2.12.3 "
                        + "SR4 b: \"When multiple END OF REEL or END OF UNIT phrases are specified, no two of them may specify "
                        + "the same file-name-2.\")");
            }
            else if (every.RECORDS() is not null || every.CLOCK_UNITS() is not null)
            {
                string phrase = every.RECORDS() is not null ? "integer-1 RECORDS" : "integer-2 CLOCK-UNITS";
                if (on is null || onFile is not null)
                    Edition.Error(DiagnosticCatalog.RerunOnPhraseRequired,
                        $"the RERUN clause's {phrase} phrase "
                        + (on is null ? "has no ON phrase" : $"names the file '{onFile!.DisplayName}' in its ON phrase")
                        + ", where implementor-name-1 is required (§1985:VII.2.12.3 SR3: \"When either the integer-1 RECORDS "
                        + "phrase or the integer-2 CLOCK-UNITS phrase is specified, implementor-name-1 must be given in the "
                        + "RERUN clause.\")");
                if (every.CLOCK_UNITS() is not null)
                {
                    if (clockUnitsSeen)
                        Edition.Error(DiagnosticCatalog.RerunPhraseRepeated,
                            "a second RERUN clause contains the CLOCK-UNITS phrase (§1985:VII.2.12.3 SR5: \"Only one RERUN "
                            + "clause containing the CLOCK-UNITS phrase may be specified.\")");
                    clockUnitsSeen = true;
                }
                else if (every.fileName() is not { } countedName)
                    Edition.Error(DiagnosticCatalog.RerunRecordsNoFile,
                        "the RERUN clause's integer-1 RECORDS phrase names no file: its format is RERUN [ON {file-name-1 | "
                        + "implementor-name-1}] EVERY {[END OF] {REEL | UNIT} | integer-1 RECORDS} OF file-name-2 ..., so "
                        + "file-name-2 is required (§1985:VII.2.12.2)");
                else if (ResolveIoControlFile(countedName, "the RERUN clause") is { } counted)
                {
                    if (!recordsFiles.Add(counted))
                        Edition.Error(DiagnosticCatalog.RerunPhraseRepeated,
                            $"a second RERUN clause's integer-1 RECORDS phrase names '{counted.DisplayName}' (§1985:VII.2.12.3 SR4 a: "
                            + "\"When multiple integer-1 RECORDS phrases are specified, no two of them may specify the same "
                            + "file-name-2.\")");
                    else if (on is not null && onFile is null)
                        RecordRerunRecords(counted, on.GetText(), every.integerLiteral().Digits());
                }
            }
            else if (every.cobolWord() is { } condition)
            {
                if (on is null)
                    Edition.Error(DiagnosticCatalog.RerunOnPhraseRequired,
                        $"the RERUN clause's condition-name-1 phrase '{condition.GetText()}' has no ON phrase: the two forms of "
                        + "the clause that write condition-name-1 name implementor-name-1 or file-name-1 in the ON phrase "
                        + "(§1985:VII.2.12.4 GR2 f, g)");
                if (_host.Symbols.Identify(condition, NameClasses.SwitchCondition, report: true) is null)
                    using (Edition.At(condition))
                        Edition.Error(DiagnosticCatalog.UndefinedReference,
                            $"the RERUN clause names '{condition.GetText()}', which is not a condition-name of a switch status: "
                            + "condition-name-1 is \"a particular status\" of a switch that \"must be defined in the SPECIAL-NAMES "
                            + "paragraph\" (§1985:VII.2.12.4 GR2 f, g)");
                else
                    _rerunConditions.Add(condition);
            }
        }
    }

    /// <summary>The RERUN clauses' condition-name-1 operands that identified a switch condition-name (<see cref="ScreenRerunClauses"/>),
    /// whose COBOL-85 uniqueness against the data items of their spelling <see cref="ResolveRerunConditions"/> asks once the data
    /// division is declared.</summary>
    private readonly List<Core.CobolWordContext> _rerunConditions = [];

    /// <summary>⛔ A RERUN CLAUSE'S condition-name-1 IS A SWITCH CONDITION-NAME REFERENCE LIKE ANY OTHER:
    /// at COBOL-85 a data item of its spelling makes it nonunique (§1985:IV.4.2.2.1.1, §1985:IV.4.3.8.1 SRL2.1), refused by the one
    /// reporter <see cref="DataBinder.ReportSwitchConditionRivalry"/>. Asked at the end of <see cref="ResolveFiles"/>, since the
    /// I-O-CONTROL paragraph is screened before the working-storage, local-storage and linkage items are declared.</summary>
    private void ResolveRerunConditions()
    {
        foreach (var condition in _rerunConditions)
            if (_host.Symbols.DataItemsRivalingSwitch(condition.GetText()) is var rivals and > 0)
                using (Edition.At(condition))
                    _host.ReportSwitchConditionRivalry(condition.GetText(), rivals);
    }

    /// <summary>The source element's APPLY COMMIT clause (ISO §2023:12.4.6.3), or null when its I-O-CONTROL
    /// paragraph writes none. The code generator registers it at the runtime element's activation (§2023:12.4.6.3.4 GR5).</summary>
    public ApplyCommitModel? ApplyCommit { get; private set; }

    /// <summary>The programs this element directly contains, whose own APPLY COMMIT clauses can name its GLOBAL items (<see cref="IsSubjectElsewhere"/>).</summary>
    private Core.NestedProgramContext[] _containedPrograms = [];

    /// <summary>The files a CONTAINER's APPLY COMMIT clause puts under commit control that this element names: its GLOBAL
    /// file-names, visible here (<see cref="FileNames.VisibleFiles"/>) and never in its own files.</summary>
    internal List<FileModel> ForeignCommitFiles() =>
        [.. _host.Symbols.Files.VisibleFiles.Where(f => f.SubjectToApplyCommit && !_host.State.Files.Declared.Contains(f)).Distinct()];

    /// <summary>Bind one APPLY COMMIT clause (ISO §2023:12.4.6.3.2: <c>APPLY COMMIT ON [ [ file-name-1 ] [ identifier-1 ] ] …</c>)
    /// and the syntax rules that need no data division: SR1/SR2 (the files), SR4 (an operand at all), SR5 (a recursive
    /// source element). SR6 (a factory or instance definition, the only class-side definitions with an I-O-CONTROL
    /// paragraph) is <c>OoEnvironmentRules</c>'s alone.
    /// The identifier-1 operands are resolved, and SR3 and SR7-SR10 asked, by <see cref="ResolveApplyCommit"/> once the
    /// data division is bound.
    /// <para>The operand list repeats an all-optional pair, so the symbol table is the only discriminator: a BARE word
    /// naming a file of THIS element's FILE-CONTROL paragraph is file-name-1 (SR1; §2023:8.4.2.2.2 gives a file-name no
    /// qualified format), anything else is identifier-1. A file of a CONTAINING element — a GLOBAL one,
    /// which SR1 and SR11 both keep out of a contained element's clause, or one with no GLOBAL clause, which SR1 keeps
    /// out — is therefore screened by <see cref="ResolveApplyCommit"/>, which decides by the element that declares what the word names,
    /// and is refused under its own rule (<see cref="ScreenEnclosingFileOperand"/>).</para>
    /// <para>A file of any organization on a mass storage device but a sort-merge or report file is accepted (§2023:9.1.18.2:
    /// <i>"Apart from sort-merge files and report writer files, any type of file on a mass storage device may be
    /// specified"</i>): the keyed organizations keep the transaction in their store (DESIGN-runtime-library.md 2.2.1.10)
    /// and the sequential ones — record sequential, line sequential and the print stream — in the transaction journal
    /// (2.2.2).</para></summary>
    private void BindApplyCommitClause(Core.ApplyCommitClauseContext apply)
    {
        if (ApplyCommit is not null)
        {
            // The clauses SR8's "the same or another APPLY COMMIT clause" and §2023:9.1.18.1's "one or more APPLY COMMIT clauses" tell apart are those of the run
            // unit's elements (§2023:9.1.18.2: "Multiple runtime elements of a run unit may have APPLY COMMIT clauses in effect"), one in each.
            Edition.Error(DiagnosticCatalog.ApplyCommitClauseRule, "APPLY COMMIT: a second APPLY COMMIT clause is written in the I-O-CONTROL paragraph, whose "
                + "general format has one: name every file and data item in it — ISO §2023:12.4.6.2: \"[ [ apply-commit-clause] . ]\", with no ellipsis");
            return;
        }
        var clause = ApplyCommit = new ApplyCommitModel { At = Edition.Cursor };
        if (_host.UnitIsRecursive || _host.UnitIsFunction)
            ApplyCommitRule("the clause is written in a recursive source element"
                + (_host.UnitIsFunction ? " (a function is always recursive, ISO §2023:8.6.6)" : ""),
                "SR5", "This clause shall not be specified in a recursive source element.");
        // SR6 (a class, factory or interface definition) is OoEnvironmentRules', which sees the definition's kind: one
        // violation, one diagnostic.
        if (apply.dataReference().Length == 0)
            ApplyCommitRule("the clause names no file and no data item", "SR4",
                "At least one file or data-item shall be specified.");
        foreach (var operand in apply.dataReference())
        {
            using var at = Edition.At(operand);
            if (operand.cobolWord() is { } word && operand.dataReferenceSuffix().Length == 0
                && _host.Symbols.IdentifyFile(word, report: true, NameReach.Own) is { } file)
            {
                if (file.IsSortMerge || file.IsReportFile)
                {
                    ApplyCommitRule($"'{file.DisplayName}' is {(file.IsSortMerge ? "a sort-merge file" : "a report file")}",
                        "SR2", "File-name-1 shall not represent a sort-merge file, nor a file used by report writer.");
                    continue;
                }
                if (clause.Files.Contains(file)) continue;   // a repeated file-name adds nothing (GR1 is about the set)
                clause.Files.Add(file);
                file.SubjectToApplyCommit = true;
                // §2023:12.4.5.9.3 SR1 — the LOCK MODE clause of the file control entry, bound before this paragraph.
                ScreenApplyCommitSubject(file, file.LockMode is not null, "LOCK MODE clause",
                    "ISO §2023:12.4.5.9.3 SR1: \"This clause shall not be specified for a file that is the subject of "
                    + "an APPLY COMMIT clause for which there is an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON "
                    + "MULTIPLE RECORDS applied automatically\"");
                continue;
            }
            clause.Identifiers.Add((_host.ClauseDataName(operand, "APPLY COMMIT identifier-1", _host.OperandSubscriptRule("", "", "", "")), Edition.Cursor));
        }
    }

    /// <summary>Post-build (the data division is bound and indexed), resolve the APPLY COMMIT clause's identifier-1
    /// operands and collect what §2023:12.4.6.3.3 SR9 makes subject to it, asking the syntax rules that need a resolved
    /// item: SR3 (an unreferenced-modified, distinct, non-overlapping 01 or 77 item of the LINKAGE, WORKING-STORAGE or
    /// LOCAL-STORAGE SECTION; the reference-modified shape is already refused by <see cref="DataBinder.ClauseDataName"/>), SR7 (no
    /// object reference), SR8 (both or neither of two 01/77 items one of which depends on the other), SR9 (the
    /// implicit items' sections) and SR10 (no BASED item). Called at the end of <see cref="ResolveFiles"/>, whose FILE
    /// STATUS, LINAGE and RECORD DEPENDING resolutions SR9 reads.</summary>
    private void ResolveApplyCommit()
    {
        if (ApplyCommit is not { } clause) return;
        var listed = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var (operand, at) in clause.Identifiers)
        {
            if (ScreenEnclosingFileOperand(operand, at)) continue;
            if (_host.ResolveClauseOperand(operand, "APPLY COMMIT identifier-1", at, out bool _) is not { } item) continue;
            using var _ = Edition.At(at);
            if (item.Level is not (1 or 77) || item.Section is not (EntrySection.WorkingStorage
                    or EntrySection.LocalStorage or EntrySection.Linkage))
            {
                ApplyCommitRule($"'{item.DisplayName}' is not a 01 or 77 level item of the linkage, working-storage or "
                    + "local-storage section", "SR3", "Multiple instances of Identifier-1 shall represent different "
                    + "non-overlapping 01 or 77 level data-items in the linkage, working-storage and local-storage sections.");
                continue;
            }
            if (!listed.Add(item) || clause.Items.Any(other => SharesStorage(item, other.Item)))
            {
                ApplyCommitRule($"'{item.DisplayName}' repeats or overlaps another identifier-1 of the clause", "SR3",
                    "Multiple instances of Identifier-1 shall represent different non-overlapping 01 or 77 level "
                    + "data-items in the linkage, working-storage and local-storage sections.");
                continue;
            }
            if (!ScreenApplyCommitItem(item, $"identifier-1 '{item.DisplayName}'")) continue;
            Add(item, ClauseOccurrence.None);
        }
        // SR9 — "the file status data items and data-items specified in the linage or record clauses of those file
        // descriptions are automatically subject to the APPLY COMMIT clause … and they shall only be specified in the
        // linkage, working-storage or local-storage sections, or in the case of the record clause also in the file section".
        // Over every file the clause names, sequential and keyed alike (§2023:9.1.18.2).
        foreach (var file in clause.Files)
        {
            using var _ = Edition.At(clause.At);
            var implicitItems = new List<(DataItem Item, ClauseOccurrence Occurrence, string What, bool FileSectionAllowed)>();
            if (file.FileStatusItem is { } fs) implicitItems.Add((fs, file.FileStatusOccurrence, "FILE STATUS", false));
            if (file.Linage is { } lin)
                foreach (var op in new[] { lin.Body, lin.Footing, lin.Top, lin.Bottom })
                    if (op?.Item is { } li) implicitItems.Add((li, op.Occurrence, "LINAGE", false));
            if (file.VaryingDependingItem is { } dep) implicitItems.Add((dep, file.VaryingDependingOccurrence, "RECORD DEPENDING", true));
            foreach (var (item, occurrence, what, fileSectionAllowed) in implicitItems)
            {
                if (item.Section is not (EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.Linkage)
                    && !(fileSectionAllowed && item.Section is EntrySection.File))
                {
                    ApplyCommitRule($"the {what} item '{item.DisplayName}' of file '{file.DisplayName}' is described outside the "
                        + "linkage, working-storage and local-storage sections", "SR9", "… they shall only be specified in "
                        + "the linkage, working-storage or local-storage sections, or in the case of the record clause also "
                        + "in the file section.");
                    continue;
                }
                if (!ScreenApplyCommitItem(item, $"the {what} item '{item.DisplayName}' of file '{file.DisplayName}'")) continue;
                if (occurrence.Arity > 0 || !clause.Items.Any(i => ReferenceEquals(i.Item, item))) Add(item, occurrence);
            }
        }
        // SR8 — "Where there is a dependency of one data item upon another, the 01 or 77 level data items that contain or
        // refer to them shall each either or neither be specified in the list of identifiers, or have been specified in identifiers already
        // subject to the same or another APPLY COMMIT clause": the dependency the data division can state between two 01/77 items is an
        // OCCURS DEPENDING ON whose object lies in another record. Asked after SR9, whose items are subject to this clause without being listed.
        foreach (var root in _host.State.Forest.Roots.Where(r => r.Section is EntrySection.WorkingStorage or EntrySection.LocalStorage
                     or EntrySection.Linkage))
            foreach (var table in DataItem.DescendantsOf(root).Prepend(root))
                if (table.OccursSpec?.Depending is { } obj && !ReferenceEquals(obj.Root, root)
                    && obj.Root.Section is EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.Linkage
                    && listed.Contains(root) != listed.Contains(obj.Root)
                    && !IsSubjectElsewhere(listed.Contains(root) ? obj : root))
                {
                    using var _ = Edition.At(clause.At);
                    ApplyCommitRule($"'{root.DisplayName}' depends on '{obj.Root.DisplayName}' (OCCURS DEPENDING ON "
                        + $"{obj.DisplayName}), and the clause names only one of them", "SR8", "Where there is a dependency "
                        + "of one data item upon another, the 01 or 77 level data items that contain or refer to them "
                        + "shall each either or neither be specified in the list of identifiers, or have been specified in "
                        + "identifiers already subject to the same or another APPLY COMMIT clause.");
                }

        void Add(DataItem item, ClauseOccurrence occurrence)
        {
            clause.Items.Add(new ApplyCommitItem(item, occurrence, OfContainer: _host.State.Forest.DeclaringDepth(item) > 0));
            item.SubjectToApplyCommit = true;
        }
    }

    /// <summary>§2023:12.4.6.3.3 SR8's second leg for an item this clause does not list: is it, or an item it is subordinate to, "already subject to the same or
    /// another APPLY COMMIT clause"? Known here: this clause's SR9 items, a containing program's clause (bound before this one), and a contained program's, which
    /// can name this element's GLOBAL items. An external item or a linkage item can be named in the clause of an element compiled apart, so nothing
    /// written here breaks the rule for it.</summary>
    private bool IsSubjectElsewhere(DataItem item)
    {
        if (item.HasExternalAttribute || item.Section is EntrySection.Linkage) return true;
        for (DataItem? i = item; i is not null; i = i.Parent)
            if (i.SubjectToApplyCommit) return true;
        return item.Root.IsGlobalName && _containedPrograms.SelectMany(_host.ClaimScans.CommitOperands)
            .Any(written => _host.Symbols.IdentifyDataName(written, Model.Scope.Program, report: false).Any(i => ReferenceEquals(i, item) || ReferenceEquals(i, item.Root)));
    }

    /// <summary>§2023:12.4.6.3.3 SR11, quoted (cite.py --check 12.4.6.3.3).</summary>
    private const string Sr11Text = "Where a file or record area is declared with the GLOBAL clause, it may only be "
        + "specified in the APPLY COMMIT clause of the same source element.";

    /// <summary>⛔ AN OPERAND OF THE CLAUSE THAT NAMES A FILE OR RECORD AREA OF A CONTAINING ELEMENT IS SR1's OR SR11's
    /// VIOLATION, never an undefined data-name nor an SR3 item. <see cref="BindApplyCommitClause"/> takes
    /// a bare word for file-name-1 only when this element's own FILE-CONTROL paragraph selects it; every other word is
    /// identifier-1. A container's GLOBAL file is not told COBOL1639 "no declaration in this source element gives the
    /// name" — false: it is visible here (§2023:13.18.27.4 GR1) — and the clause's own rule is reported.
    /// <para>⛔ THE OPERAND IS DECIDED BY THE ELEMENT THAT DECLARES WHAT IT NAMES, never by whether a name table holds it:
    /// a container's GLOBAL record is inherited into this unit's data-name index with its depth
    /// (<see cref="DataBinder.InheritContainerGlobalData"/>), so "the lookup found it" does not mean "declared here". The one
    /// data-name lookup (<c>SymbolTable.IdentifyDataName</c>, qualification first, then the nearest declaring element) and the
    /// depths of the other declarations the word can name are set side by side, and the NEAREST is the referenced item
    /// (§2023:8.4.6.2.1 GR3a): "If the name is declared in source element B, the item in source element B is the referenced
    /// item"; b): otherwise the nearest containing element's):</para>
    /// <list type="bullet">
    /// <item>A data item this element declares, or another kind of name (a constant, an alphabet, an index, a
    /// condition-name) declared no farther out than the GLOBAL file of the spelling (<see cref="DeclarationFact.Depth"/>):
    /// identifier-1 as written.</item>
    /// <item>A report entry nearer than any data item or file of the spelling (this element's own, against a container's
    /// GLOBAL record): the report-item refusal, §2023:13.8.6.2.3 (<see cref="ReportSection.ReportItemReferences.ReportEntryReferenceRefused"/>).</item>
    /// <item>A container's GLOBAL file, bare and no farther than any data item of the spelling: SR11 — <i>"Where a file or
    /// record area is declared with the GLOBAL clause, it may only be specified in the APPLY COMMIT clause of the same
    /// source element"</i>; the file is outside this element's FILE-CONTROL paragraph too, so SR1 is broken with it, in
    /// the one report.</item>
    /// <item>The one data item the lookup identifies is a container's GLOBAL record area
    /// (<see cref="InheritedGlobals.RecordAreas"/>), bare or with its file-report-qualifier (§2023:8.4.2.2.2 Format 1): SR11's
    /// other noun. Two GLOBAL files' records of one name are told apart by that qualifier, as any data-name is.</item>
    /// <item>No visible declaration, and a container's file with no GLOBAL clause of the spelling: SR1 — <i>"File-name-1
    /// shall be specified in the FILE-CONTROL paragraph of the source element that contains this clause"</i>.</item>
    /// </list>
    /// Anything else (a container's GLOBAL working-storage item, an ambiguous or undefined reference) resolves as written
    /// (<see cref="DataBinder.ResolveClauseOperand"/>).</summary>
    /// <returns>true after reporting — the operand is refused and goes no further.</returns>
    private bool ScreenEnclosingFileOperand(WrittenDataName operand, Editions.DiagnosticCursor at)
    {
        var (name, quals) = operand;
        var dataItems = _host.Symbols.IdentifyDataName(operand, Model.Scope.Program);
        if (dataItems.Any(i => _host.State.Forest.DeclaringDepth(i) == 0)) return false;   // the nearest tier is this element's own
        DeclarationFact? global = quals.Count == 0 ? _host.Symbols.Declared.InheritedFile(name) : null;
        int fileDepth = global?.Depth ?? int.MaxValue;
        // A constant-, index- or condition-name no farther than the GLOBAL file is the referenced item (§2023:8.4.6.2.1 GR3), and
        // the operand resolves as written to its own refusal; a farther one does not hide the file (a
        // container's GLOBAL table's INDEXED BY RELF must not beat a nearer container's GLOBAL file RELF).
        if (_host.Symbols.Declared.OtherThanData(name, quals, Model.Scope.Program) is { } declared
            && declared.Kind != DeclarationKind.FileName && declared.Depth <= fileDepth) return false;
        string written = operand.Written;
        using var reportAt = Edition.At(at);
        if (_host.Symbols.Declared.ReportEntriesNamed(name, quals) is [var entry, ..] && entry.Depth < fileDepth
            && !dataItems.Any(i => _host.State.Forest.DeclaringDepth(i) <= entry.Depth))
            // At COBOL-85 a sum counter is a data-name, not refused (it returns false with its counter), and the operand then
            // resolves as written.
            return _host.ReportReferences.ReportItemOperandRefused(dataItems, $"APPLY COMMIT identifier-1 '{written}'", operand, out _);
        if (global is not null && !dataItems.Any(i => _host.State.Forest.DeclaringDepth(i) < fileDepth))
        {
            ApplyCommitRule($"'{global.Value.Spelling}' is a file of a containing source element declared with the GLOBAL clause, "
                + "and it is not specified in the FILE-CONTROL paragraph of this source element either (SR1)", "SR11", Sr11Text);
            return true;
        }
        if (dataItems.Single is { } item && _host.State.Inherited.RecordAreas.TryGetValue(item, out var owner))
        {
            ApplyCommitRule($"'{written}' is a record area of file '{owner.DisplayName}' declared with the GLOBAL clause in a "
                + "containing source element", "SR11", Sr11Text);
            return true;
        }
        if (dataItems.Count == 0 && _host.Symbols.Files.ContainerLocalFileSpelled(operand) is { } local)
        {
            ApplyCommitRule($"'{local.DisplayName}' is a file of a containing source element, not specified in the "
                + "FILE-CONTROL paragraph of this one (it has no GLOBAL clause, so it is not visible here)", "SR1",
                "File-name-1 shall be specified in the FILE-CONTROL paragraph of the source element that contains this clause.");
            return true;
        }
        return false;
    }

    /// <summary>SR7 and SR10 over one item the clause saves: no object reference within it (ISO §2023:12.4.6.3.3 SR7, and
    /// §2023:9.1.18.6: "Data items containing object references are not permitted in APPLY COMMIT clauses") and no BASED
    /// item (SR10). Returns whether both hold.</summary>
    private bool ScreenApplyCommitItem(DataItem item, string what)
    {
        if (DataItem.DescendantsOf(item).Prepend(item).FirstOrDefault(i => i.Pic?.Usage == Usage.ObjectReference) is { } objRef)
        {
            ApplyCommitRule($"{what} contains the object reference '{objRef.DisplayName}'", "SR7",
                "APPLY COMMIT clauses shall not include data items containing object-reference data items.");
            return false;
        }
        if (item.IsBased || item.Root.IsBased)
        {
            ApplyCommitRule($"{what} is subject to a BASED clause", "SR10", "No data items referenced by the FILE STATUS "
                + "clause, the LINAGE clause, the RECORD clause, or separately specified in the APPLY COMMIT clause shall "
                + "be subject to a BASED clause.");
            return false;
        }
        return true;
    }

    /// <summary>Whether two 01/77 items occupy any storage in common — the one 01-level way to overlap is a REDEFINES
    /// (§2023:13.18.44), so the test follows each item's redefinition chain to the storage it starts.</summary>
    private static bool SharesStorage(DataItem a, DataItem b)
    {
        static DataItem Base(DataItem i) { while (i.RedefinesTarget is { } t) i = t; return i; }
        return ReferenceEquals(Base(a), Base(b));
    }

    /// <summary>⛔ THE ONE REPORT of the APPLY COMMIT clause's own syntax rules (COBOL4709; ISO §2023:12.4.6.3.3).</summary>
    private void ApplyCommitRule(string what, string rule, string quoted) =>
        Edition.Error(DiagnosticCatalog.ApplyCommitClauseRule, $"APPLY COMMIT: {what} — ISO §2023:12.4.6.3.3 {rule}: \"{quoted}\"");

    /// <summary>⛔ THE ONE REPORT FOR THE APPLY COMMIT ANTECEDENT FAMILY — the syntax rules of CLAIMED
    /// clauses and statements whose antecedent is "a file subject to an APPLY COMMIT clause": §2023:12.4.5.9.3 SR1 (the
    /// LOCK MODE clause), §2023:12.4.6.4.3 SR11 (a SAME clause mixing subject and non-subject files), §2023:14.9.27.3 SR7 (OPEN's
    /// sharing phrase), §2023:14.9.30.3 SR5 / §2023:14.9.35.3 SR5 (READ's and REWRITE's lock phrases) and §2023:14.9.47.3 SR2
    /// (UNLOCK). Each caller passes its own rule quoted with its citation; the fact is
    /// <see cref="FileModel.SubjectToApplyCommit"/>, recorded off this paragraph.
    /// <para>Each rule is enforced here in its own right (COBOL2974): since the APPLY COMMIT clause is
    /// accepted for the keyed organizations, so every one of these forbidden shapes is a program a user can write.
    /// (§2023:12.4.6.4.4 GR3, the family's seventh member, is a general rule about an ACTIVE clause's sharing at run time,
    /// not a syntax rule.)</para></summary>
    /// <param name="file">The file the clause or statement names.</param>
    /// <param name="written">Whether the source wrote the construct the rule forbids for such a file.</param>
    /// <param name="what">The construct as written, for the message.</param>
    /// <param name="rule">The caller's own rule, quoted with its citation.</param>
    /// <returns>true when the rule holds; false after reporting.</returns>
    internal bool ScreenApplyCommitSubject(FileModel file, bool written, string what, string rule)
    {
        if (!(written && file.SubjectToApplyCommit)) return true;
        Edition.Error(DiagnosticCatalog.ApplyCommitSubjectRule, $"{what} — the file '{file.DisplayName}' is named in an "
            + $"I-O-CONTROL APPLY COMMIT clause, and {rule}.");
        return false;
    }

    /// <summary>Only SAME RECORD AREA shares storage (Format 2) — SORT/SORT-MERGE AREA is Format 3, and SAME AREA
    /// (Format 1) gives no record-area effect either (docs/CONFORMANCE.md §7, A.1 items 168-169).
    /// <para>⛔ THE GROUP IS ONE STORAGE AREA FOR THE WHOLE RUNTIME ELEMENT, and that is also §2023:14.9.6.4 GR7's
    /// answer for CLOSE. GR7: "If file-name-1 is specified in a SAME RECORD AREA clause, the record area
    /// is available to the runtime element if any of the file connectors referenced by the other
    /// file-names in that SAME RECORD AREA clause are open." The area emitted here is a live typed field
    /// of the program class, so a CLOSE of one member cannot take it away from a still-open sibling —
    /// GR7's availability branch holds STRUCTURALLY, not by omission (pinned by
    /// the conformance-suite test pb235_same_record_area_close). GR7's other branch — a successful CLOSE with no open
    /// member left makes the area UNAVAILABLE — carries no obligation a conforming program can observe:
    /// the standard defines nothing about referencing an unavailable record area (and Annex A.2 item 5
    /// makes the unsuccessful case outright undefined), so WiseOwl COBOL's determination is that the storage
    /// KEEPS ITS LAST CONTENT, documented at docs/CONFORMANCE.md §7, A.1 item 24.</para></summary>
    private static void LinkSameRecordArea(SameClause clause)
    {
        DataItem? anchor = null;
        foreach (var f in clause.Members)
        {
            if (f.Records.Count == 0) continue;
            // The area's CHARACTER half is linked here; an out-of-line record (RecordLayout.IsOutOfLineRecord —
            // D-FRA) has no window over it and reaches the shared area through
            // FileModel.OutOfLineRecords, which is why every sharing file knows its peers
            // (FileModel.SameRecordAreaPeers, derived from the clause just recorded).
            if (f.CharacterAnchor is not { } fAnchor) continue;
            if (anchor is null) { anchor = fAnchor; continue; }
            // §2023:12.4.6.4.4 GR2: "equivalent to an implicit redefinition of the area with records aligned on the
            // leftmost byte position" — implicit, like the FD's own records.
            if (!ReferenceEquals(fAnchor, anchor) && fAnchor.RedefinesTarget is null)
                fAnchor.SetRedefinition(anchor, RedefinitionKind.SameRecordArea);
        }
    }

    /// <summary>One SAME clause as bound: its parse node (the position every rule reports at), its membership model
    /// and whether EVERY operand resolved to a file of this source element — a rule that asks what the clause
    /// contains (SR8) is silent about a clause whose own name resolution already failed.</summary>
    private readonly record struct SameSite(Core.SameClauseContext Ctx, SameClause Clause, bool Complete);

    /// <summary>⛔ THE OPERAND RULES OF ONE SAME CLAUSE, returning the files its operands resolve
    /// to and whether all of them did.
    /// <para>The format prints <c>file-name-1 { file-name-2 } …</c> in all three formats (§2023:12.4.6.4.2), the braces
    /// REQUIRING a file-name-2, and §2023:12.4.6.4.4 GR1/GR2 define the clause over "two or more files referenced by
    /// file-name-1, file-name-2" — so a clause naming fewer than two distinct files is not a legal form (the
    /// grammar admits it, superset-parse / bind-narrow). SR2: each operand "shall be specified in the FILE-CONTROL
    /// paragraph of the source element that contains this SAME clause" — <c>SymbolTable</c>'s own file-names holds exactly
    /// this unit's own files here (a containing program's GLOBAL files merge in after the unit's data binds, so a
    /// SAME clause cannot name one) — so a name that is no file, or a data-name, is refused rather than dropped.
    /// SR3: the operands "shall not reference an external file connector".</para></summary>
    private (List<FileModel> Members, bool Complete) ScreenSameOperands(Core.SameClauseContext same, string written)
    {
        // COBOL-85 states the rules of a SAME clause in the sequential I-O module (SAME [RECORD] AREA, chapter VII) and, for
        // the clause that names a sort or merge file, in the sort-merge module (SAME RECORD/SORT/SORT-MERGE AREA, chapter XI).
        bool sortFamily = same.SORT() is not null || same.SORT_MERGE() is not null;
        var members = new List<FileModel>();
        bool complete = true;
        foreach (var fn in same.fileName())
        {
            string name = fn.GetText();
            using var _ = Edition.At(fn);
            if (_host.Symbols.IdentifyFile(fn, report: true, NameReach.Own) is not { } file)
            {
                complete = false;
                Edition.Error(DiagnosticCatalog.SameClauseRule,
                    $"{written}: '{name}' is not a file specified in the FILE-CONTROL paragraph of this source element "
                    + "(" + Edition.Edition.CiteRule(sortFamily ? "§1985:XI.2.5.3 SR1" : "§1985:VII.2.13.3 SR1",
                        "§2023:12.4.6.4.3 SR2",
                        y2002: "§2002:12.3.6.2 SR2",
                        y2014: "§2014:12.4.6.2 SR2") + ": "
                    + Edition.Edition.Cite("\"File-name-1 and file-name-2 must be specified in the FILE-CONTROL paragraph of the same program.\"",
                        "\"File-name-1 and file-name-2 shall be specified in the FILE-CONTROL paragraph of the source element that contains this SAME clause.\"",
                        y2002: "\"File-name-1 and file-name-2 shall be specified in the FILE-CONTROL paragraph of the source element that contains this SAME clause.\"",
                        y2014: "\"File-name-1 and file-name-2 shall be specified in the FILE-CONTROL paragraph of the source element that contains this SAME clause.\"")
                    + ")");
                continue;
            }
            if (file.IsExternal)
            {
                complete = false;
                Edition.Error(DiagnosticCatalog.SameClauseRule,
                    $"{written}: file '{name}' references an external file connector ("
                    + Edition.Edition.CiteRule(sortFamily ? "§1985:XI.2.5.3 SR2" : "§1985:VII.2.13.3 SR2", "§2023:12.4.6.4.3 SR3",
                        y2002: "§2002:12.3.6.2 SR3",
                        y2014: "§2014:12.4.6.2 SR3") + ": "
                    + Edition.Edition.Cite("\"File-name-1 and file-name-2 may not reference an external file connector.\"",
                        "\"File-name-1 and file-name-2 shall not reference an external file connector.\"", y2002: "\"File-name-1 and file-name-2 shall not reference an external file connector.\"",
                        y2014: "\"File-name-1 and file-name-2 shall not reference an external file connector.\"") + ")");
                continue;
            }
            if (!members.Contains(file)) members.Add(file);
        }
        if (FileNames.DistinctFileNamesWritten(same) is var distinct && distinct < 2)
        {
            using var _ = Edition.At(same);
            Edition.Error(DiagnosticCatalog.SameClauseRule,
                $"{written} names {(distinct == 0 ? "no file" : "only one file")}: every SAME format prints "
                + "\"file-name-1 { file-name-2 } …\" ("
                + Edition.Edition.CiteRule(sortFamily ? "§1985:XI.2.5.2" : "§1985:VII.2.13.2", "§2023:12.4.6.4.2",
                    y2002: "§2002:12.3.6.1",
                    y2014: "§2014:12.4.6.1")
                + ") and the clause is defined over \"two or more "
                + "files referenced by file-name-1, file-name-2\" ("
                + Edition.Edition.CiteRule(sortFamily ? "§1985:XI.2.5.4 GR1" : "§1985:VII.2.13.4 GR1", "§2023:12.4.6.4.4 GR1, GR2",
                    y2002: "§2002:12.3.6.3 GR1, GR2", y2014: "§2014:12.4.6.3 GR1, GR2") + ")");
        }
        return (members, complete);
    }

    /// <summary>What a file IS to the SAME clause (§2023:12.4.6.4.3 SR5-SR7 sort the file-names into three kinds).</summary>
    private enum SameFileKind { Report, SortMerge, Other }

    private static SameFileKind SameKindOf(FileModel f) =>
        f.IsSortMerge ? SameFileKind.SortMerge : f.IsReportFile ? SameFileKind.Report : SameFileKind.Other;

    /// <summary>The standard's own words for one cell of <see cref="SameOccurrenceRule"/>: the limit, the citation that
    /// prints it and the rule's text.</summary>
    private readonly record struct SameLimit(int Max, string Cite, string Text);

    /// <summary>⛔ THE OCCURRENCE TABLE: how many SAME clauses of one format a file of one kind may be named in
    /// (§2023:12.4.6.4.3 SR5, SR6, SR7 — one rule shape, three rows) and the rule's own words. Both axes are switched
    /// BY AN UNREACHABLE-THROW arm only, so a new <see cref="SameFileKind"/> or <see cref="SameClauseKind"/> member
    /// fails loudly on its first SAME clause instead of falling into a silently unlimited cell.
    /// <para>The EDITION is the third axis: below 2002 only the report-file row differs. §1985:XIII.2.4.3 SR2
    /// lets a report file appear "in a SAME clause for which the RECORD phrase is not specified" — SAME AREA
    /// (§1985:VII.2.13.3 SR3a limits it to one) and SAME SORT / SORT-MERGE AREA (§1985:XI.2.5.3 SR5b limits only a sort or merge
    /// file, so a report file is named in as many as the program writes) — where §2002:12.3.6.2 SR5 and §2023:12.4.6.4.3 SR5 bar it
    /// from the sort-merge-area format. The sort-merge and other rows are the same words at every edition
    /// (§1985:VII.2.13.3 SR3a-b, §1985:XI.2.5.3 SR5a-b).</para></summary>
    private SameLimit SameOccurrenceRule(SameFileKind kind, SameClauseKind format) => kind switch
    {
        SameFileKind.Report when Edition.Edition.Year < 2002 => new(format switch
        {
            SameClauseKind.Area => 1,
            SameClauseKind.RecordArea => 0,
            SameClauseKind.SortMergeArea => int.MaxValue,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, "§1985:XIII.2.4.3 SR2", "a file-name that represents a report file can appear in a SAME clause for which the "
            + "RECORD phrase is not specified, so in a SAME AREA clause (at most one) and in a SAME SORT or SORT-MERGE AREA "
            + "clause, and in no SAME RECORD AREA clause"),
        SameFileKind.Report => new(format switch
        {
            SameClauseKind.Area => 1,
            SameClauseKind.RecordArea => 0,
            SameClauseKind.SortMergeArea => 0,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, "ISO §2023:12.4.6.4.3 SR5", "a given file-name that represents a report file may be specified in one file-area format SAME clause "
            + "and shall not be specified in a record-area format or sort-merge-area format SAME clause"),
        SameFileKind.SortMerge when Edition.Edition.Year < 2002 => new(format switch
        {
            SameClauseKind.Area => 0,
            SameClauseKind.RecordArea => 1,
            SameClauseKind.SortMergeArea => 1,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, format switch
        {
            SameClauseKind.Area => "§1985:XI.2.5.3 SR4",
            SameClauseKind.RecordArea => "§1985:XI.2.5.3 SR5a",
            SameClauseKind.SortMergeArea => "§1985:XI.2.5.3 SR5b",
            _ => throw new System.Diagnostics.UnreachableException(),
        }, format switch
        {
            SameClauseKind.Area => "a file-name that represents a sort or merge file must not appear in the SAME clause unless the "
                + "SORT, SORT-MERGE, or RECORD phrase is used",
            SameClauseKind.RecordArea => "a file-name must not appear in more than one SAME RECORD AREA clause",
            SameClauseKind.SortMergeArea => "a file-name that represents a sort or merge file must not appear in more than one SAME "
                + "SORT AREA or SAME SORT-MERGE AREA clause",
            _ => throw new System.Diagnostics.UnreachableException(),
        }),
        SameFileKind.SortMerge => new(format switch
        {
            SameClauseKind.Area => 0,
            SameClauseKind.RecordArea => 1,
            SameClauseKind.SortMergeArea => 1,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, "ISO §2023:12.4.6.4.3 SR6", "a given file-name that represents a sort or merge file may be specified in one record-area format SAME "
            + "clause and in one sort-merge-area SAME clause, and shall not be specified in a file-area format SAME clause"),
        SameFileKind.Other when Edition.Edition.Year < 2002 => new(format switch
        {
            SameClauseKind.Area => 1,
            SameClauseKind.RecordArea => 1,
            SameClauseKind.SortMergeArea => int.MaxValue,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, format switch
        {
            SameClauseKind.Area => "§1985:VII.2.13.3 SR3a",
            SameClauseKind.RecordArea => "§1985:VII.2.13.3 SR3b",
            SameClauseKind.SortMergeArea => "§1985:XI.2.5.3 SR5",
            _ => throw new System.Diagnostics.UnreachableException(),
        }, format switch
        {
            SameClauseKind.Area => "a file-name must not appear in more than one SAME AREA clause",
            SameClauseKind.RecordArea => "a file-name must not appear in more than one SAME RECORD AREA clause",
            SameClauseKind.SortMergeArea => "a file-name that does not represent a sort or merge file may appear in any number of "
                + "SAME SORT AREA or SAME SORT-MERGE AREA clauses",
            _ => throw new System.Diagnostics.UnreachableException(),
        }),
        SameFileKind.Other => new(format switch
        {
            SameClauseKind.Area => 1,
            SameClauseKind.RecordArea => 1,
            SameClauseKind.SortMergeArea => int.MaxValue,
            _ => throw new System.Diagnostics.UnreachableException(),
        }, "ISO §2023:12.4.6.4.3 SR7", "a given file-name that represents a file other than a report file or a sort or merge file may be "
            + "specified in one file-area format, in one record-area format, and in one or more sort-merge-area format "
            + "SAME clauses"),
        _ => throw new System.Diagnostics.UnreachableException(),
    };

    private static string SameKindName(SameFileKind kind) => kind switch
    {
        SameFileKind.Report => "report file",
        SameFileKind.SortMerge => "sort or merge file",
        SameFileKind.Other => "file",
        _ => throw new System.Diagnostics.UnreachableException(),
    };

    private static string SameFormatName(SameClauseKind format) => format switch
    {
        SameClauseKind.Area => "file-area",
        SameClauseKind.RecordArea => "record-area",
        SameClauseKind.SortMergeArea => "sort-merge-area",
        _ => throw new System.Diagnostics.UnreachableException(),
    };

    /// <summary>⛔ THE CROSS-CLAUSE RULES OF THE SAME CLAUSES OF ONE I-O-CONTROL PARAGRAPH (§2023:12.4.6.4.3 SR5-SR10), over the membership every clause recorded: the per-file occurrence limits
    /// (<see cref="SameOccurrenceRule"/> — SR5, SR6, SR7), SR8 (a sort-merge-area clause names a sort or merge
    /// file), SR9 (a file-area clause that shares a file with a record-area clause is wholly inside it) and SR10 (a
    /// file-area clause is wholly inside every sort-merge-area clause that names one of its non-sort files). Both
    /// the SORT and the SORT-MERGE spelling are the one sort-merge-area format (SR1), which is what
    /// <see cref="SameClauseKind"/> says.</summary>
    private void ScreenSameClauses(IReadOnlyList<SameSite> sites)
    {
        var count = new Dictionary<(FileModel, SameClauseKind), int>();
        foreach (var site in sites)
            foreach (var f in site.Clause.Members)
            {
                var role = SameKindOf(f);
                var (max, cite, text) = SameOccurrenceRule(role, site.Clause.Kind);
                count[(f, site.Clause.Kind)] = count.GetValueOrDefault((f, site.Clause.Kind)) + 1;
                if (count[(f, site.Clause.Kind)] <= max) continue;
                using var _ = Edition.At(site.Ctx);
                Edition.Error(DiagnosticCatalog.SameClauseRule,
                    $"{site.Clause.Written}: {SameKindName(role)} '{f.DisplayName}' "
                    + (max == 0 ? $"is named in a {SameFormatName(site.Clause.Kind)} format clause, which its kind bars"
                                : $"is named in more than one {SameFormatName(site.Clause.Kind)} format clause")
                    + $" ({cite}: {text})");
            }

        // §2023:13.18.27.3 SR2: the GLOBAL clause is written on neither the file description entry nor a
        // record description entry of any file the record-area clause shares.
        foreach (var site in sites.Where(s => s.Clause.Kind == SameClauseKind.RecordArea))
            foreach (var f in site.Clause.Members)
            {
                string? where = f.IsGlobal ? "file description entry"
                    : f.Records.Any(r => r.Writes(DataClauseKind.Global)) ? "record description entry" : null;
                if (where is null) continue;
                using var _ = Edition.At(site.Ctx);
                Edition.Error(DiagnosticCatalog.SameClauseRule,
                    $"{site.Clause.Written}: the {where} of file '{f.DisplayName}' includes the GLOBAL clause ("
                    + Edition.Edition.CiteRuleByChain("§2023:13.18.27.3 SR2", y2002: "§2002:13.16.25.2 SR2", y2014: "§2014:13.18.27.2 SR2")
                    + ": \"If the SAME RECORD AREA clause is specified for several files, the record description "
                    + "entries or the file description entries for these files "
                    + Edition.Edition.Cite("must", "shall", y2002: "shall", y2014: "shall") + " not include the GLOBAL clause.\")");
            }

        foreach (var site in sites)
        {
            if (site.Clause.Kind != SameClauseKind.SortMergeArea || !site.Complete
                || site.Clause.Members.Any(m => m.IsSortMerge)) continue;
            using var _ = Edition.At(site.Ctx);
            Edition.Error(DiagnosticCatalog.SameClauseRule,
                $"{site.Clause.Written} names no sort or merge file ("
                + Edition.Edition.CiteRule("§1985:XI.2.5.4 GR2: \"If the SAME SORT AREA or SAME SORT-MERGE AREA clause is used, at least one "
                        + "of the file-names must represent a sort or merge file.\"",
                    "§2023:12.4.6.4.3 SR8: \"At least one file-name specified in a sort-merge-area format SAME clause shall represent "
                        + "a sort or merge file.\"",
                    y2002: "§2002:12.3.6.2 SR8: \"At least one file-name specified in a sort-merge-area format SAME clause shall represent "
                        + "a sort or merge file.\"",
                    y2014: "§2014:12.4.6.2 SR8: \"At least one file-name specified in a sort-merge-area format SAME clause shall represent "
                        + "a sort or merge file.\"") + ")");
        }

        foreach (var area in sites.Where(s => s.Clause.Kind == SameClauseKind.Area))
            foreach (var record in sites.Where(s => s.Clause.Kind == SameClauseKind.RecordArea))
            {
                var missing = SameMissingFrom(area.Clause, record.Clause);
                if (missing.Count == 0 || missing.Count == area.Clause.Members.Count) continue;
                using var _ = Edition.At(record.Ctx);
                Edition.Error(DiagnosticCatalog.SameClauseRule,
                    $"{record.Clause.Written} shares files with {area.Clause.Written} but omits {SameNames(missing)} "
                    + "(" + Edition.Edition.CiteRule("§1985:VII.2.13.3 SR3c: \"If one or more file-names of a SAME AREA clause appear in a "
                            + "SAME RECORD AREA clause, all of the file-names in that SAME AREA clause must appear in the SAME RECORD AREA clause.\"",
                        "§2023:12.4.6.4.3 SR9: \"If one or more file-names specified in a file-area format SAME clause "
                            + "are also specified in a record-area format SAME clause, all of the file-names specified in the "
                            + "file-area format SAME clause shall also be specified in the record-area format SAME clause.\"",
                        y2002: "§2002:12.3.6.2 SR9: \"If one or more file-names specified in a file-area format SAME clause "
                            + "are also specified in a record-area format SAME clause, all of the file-names specified in the "
                            + "file-area format SAME clause shall also be specified in the record-area format SAME clause.\"",
                        y2014: "§2014:12.4.6.2 SR9: \"If one or more file-names specified in a file-area format SAME clause "
                            + "are also specified in a record-area format SAME clause, all of the file-names specified in the "
                            + "file-area format SAME clause shall also be specified in the record-area format SAME clause.\"") + ")");
            }

        // SR10 asks the file-area format only. §1985:XI.2.5.3 SR5c says "that SAME clause" and could be read to take in
        // SAME RECORD AREA, but the validated NIST program ST135A writes a record-area clause that shares USELESS-FILE
        // with a SAME SORT clause and omits DEADWEIGHT-FILE, so that reading is not the standard's.
        foreach (var area in sites.Where(s => s.Clause.Kind == SameClauseKind.Area))
        {
            var reported = new HashSet<SameSite>();
            foreach (var f in area.Clause.Members.Where(m => SameKindOf(m) != SameFileKind.SortMerge))
                foreach (var sm in sites.Where(s => s.Clause.Kind == SameClauseKind.SortMergeArea && s.Clause.Members.Contains(f)))
                {
                    var missing = SameMissingFrom(area.Clause, sm.Clause);
                    if (missing.Count == 0 || !reported.Add(sm)) continue;
                    using var _ = Edition.At(sm.Ctx);
                    Edition.Error(DiagnosticCatalog.SameClauseRule,
                        $"{sm.Clause.Written} names '{f.DisplayName}', which {area.Clause.Written} also names, but omits "
                        + $"{SameNames(missing)} (" + Edition.Edition.CiteRule("§1985:XI.2.5.3 SR5c: \"If a file-name that does not represent "
                                + "a sort or merge file appears in a SAME clause (see page VII-19) and one or more SAME SORT AREA or SAME SORT-MERGE AREA clauses, all of "
                                + "the files named in that SAME clause must be named in that SAME SORT AREA or SAME SORT-MERGE AREA clause(s).\"",
                            "§2023:12.4.6.4.3 SR10: \"If a file-name that represents a file other "
                                + "than a sort or merge file is specified in a file-area format SAME clause and in one or more "
                                + "sort-merge-area format SAME clauses, all of the file-names specified in that file-area "
                                + "format SAME clause shall also be specified in those sort-merge-area format SAME clause(s).\"",
                            y2002: "§2002:12.3.6.2 SR10: \"If a file-name that represents a file other "
                                + "than a sort or merge file is specified in a file-area format SAME clause and in one or more "
                                + "sort-merge-area format SAME clauses, all of the file-names specified in that file-area "
                                + "format SAME clause shall also be specified in those sort-merge-area format SAME clause(s).\"",
                            y2014: "§2014:12.4.6.2 SR10: \"If a file-name that represents a file other "
                                + "than a sort or merge file is specified in a file-area format SAME clause and in one or more "
                                + "sort-merge-area format SAME clauses, all of the file-names specified in that file-area "
                                + "format SAME clause shall also be specified in those sort-merge-area format SAME clause(s).\"") + ")");
                }
        }
    }

    private static List<FileModel> SameMissingFrom(SameClause subset, SameClause superset) =>
        subset.Members.Where(m => !superset.Members.Contains(m)).ToList();

    private static string SameNames(IEnumerable<FileModel> files) =>
        string.Join(", ", files.Select(f => $"'{f.DisplayName}'"));
}
