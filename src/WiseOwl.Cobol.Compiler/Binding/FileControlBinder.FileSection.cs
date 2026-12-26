// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// The FILE SECTION half of the file binder (ISO §2023:13.4.5 FD, §2023:13.4.6 SD; DESIGN-architecture-review §8.3 (1)):
/// binds the FD and SD entries into the storage forest and onto the <see cref="FileModel"/>s the SELECT entries declared
/// (<see cref="BindFileSection"/>, with the RECORD, BLOCK CONTAINS and LINAGE clauses and the implied record of a record-less
/// FD), and screens that every SELECT has its description (<see cref="ScreenSelectsHaveDescriptions"/>, §2023:12.4.5.2 SR3). The
/// post-build half is <c>FileControlBinder.Resolve.cs</c>.
/// </summary>
public sealed partial class FileControlBinder
{
    /// <summary>The 1985 rule that a file-name has one file control entry and a description is its module's: a relative or an
    /// indexed file's by its organization, a report file's and a sort or merge file's by its description. A file with no
    /// description is one of no known kind where its entry leaves the organization sequential, so the three rules are named.</summary>
    private static string SelectRule1985(FileModel file) => file switch
    {
        { IsSortMerge: true } => "§1985:XI.2.3.3 SR1",
        { IsReportFile: true } => "§1985:XIII.2.3.3 SR2",
        { Organization: FileOrganization.Relative } => "§1985:VIII.2.3.3 SR2",
        { Organization: FileOrganization.Indexed } => "§1985:IX.2.3.3 SR2",
        { HasFd: false } => "§1985:VII.2.3.3 SR2 (of a report file §1985:XIII.2.3.3 SR2, of a sort or merge file §1985:XI.2.3.3 SR1)",
        _ => "§1985:VII.2.3.3 SR2",
    };

    /// <summary>Each file control entry of a file-name an earlier one specifies: its place, and the file of the first entry.</summary>
    private readonly List<(DiagnosticCursor At, FileModel First)> _selectedAgain = [];

    /// <summary>ISO §2023:12.4.5.2 SR2 — one SELECT per file-name. Asked once every FD and SD has attached: the 1985 rule is that of
    /// the file's module, and a report file and a sort or merge file are known by their descriptions (<see cref="SelectRule1985"/>).</summary>
    internal void ScreenFileNamesSelectedOnce()
    {
        foreach (var (at, first) in _selectedAgain)
        {
            using var _ = Edition.At(at);
            string subject = first.IsSortMerge ? "Each sort or merge file described" : first.IsReportFile ? "Each report file described" : "Each file-name";
            Edition.Error(DiagnosticCatalog.FileNameSelectedTwice, $"file-name '{first.CobolName}' is specified in a second "
                + "SELECT clause; "
                + Edition.Edition.CiteRule($"{SelectRule1985(first)}: \"{subject} in the Data Division must be specified only once in the FILE-CONTROL paragraph.\"",
                    "§2023:12.4.5.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\"",
                    y2002: "§2002:12.3.4.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\"",
                    y2014: "§2014:12.4.4.2 SR2: \"A given file-name may be specified in only one SELECT clause within a factory, function, object, or program.\""));
        }
    }

    /// <summary>ISO §2023:12.4.5.2 SR3 — <i>"For each file-name specified in a SELECT clause, there shall be a file
    /// description entry or a sort-merge file description entry in the file section of the factory, function,
    /// object, or program in which the SELECT clause is specified."</i> Asked once every FD and SD has attached
    /// (both set <see cref="FileModel.HasFd"/>), and separately from <see cref="BindFileSection"/> because a unit
    /// with no FILE SECTION at all has the same obligation. A SELECT with no description would compile clean,
    /// and its first OPEN would abort the run unit as "a compiler defect". The opposite direction, an
    /// FD or SD that no SELECT names, is reported where the entry binds.</summary>
    internal void ScreenSelectsHaveDescriptions()
    {
        foreach (var (name, file) in _host.Symbols.Files.SelectedFiles)
        {
            if (file.HasFd || ReferenceEquals(file, _namedByUnselected)) continue;   // (reported at the one description that no SELECT names)
            using var _ = Edition.At(file.EntryAt);
            Edition.Error(DiagnosticCatalog.SelectWithoutFileDescription, $"file '{name}' is specified in a SELECT "
                + "clause but has no file description entry (FD) or sort-merge file description entry (SD); "
                + Edition.Edition.CiteRule(SelectRule1985(file), "§2023:12.4.5.2 SR3",
                    y2002: "§2002:12.3.4.2 SR3",
                    y2014: "§2014:12.4.4.2 SR3"));
        }
    }

    /// <summary>The file whose SELECT clause has no description, when it is the only one and exactly one FD or SD names a file no SELECT specifies: one
    /// misspelt file-name leaves exactly this pair, so it is one report, at the description, and names both entries. Null otherwise.</summary>
    private FileModel? _namedByUnselected;

    private FileModel? SelectOfTheUnselectedDescription(Core.FileSectionContext fs)
    {
        List<string> described = [.. fs.fileDescriptionEntry().Select(static fd => fd.fileName())
            .Concat(fs.sortMergeDescriptionEntry().Select(static sd => sd.fileName())).OfType<Core.FileNameContext>().Select(static n => n.GetText())];
        var selected = _host.Symbols.Files.SelectedFiles.ToList();
        return described.Count(d => !selected.Any(s => CobolNames.Same(s.Item1, d))) == 1
            && selected.Where(s => !described.Any(d => CobolNames.Same(s.Item1, d))).ToList() is [var (_, file)] ? file : null;
    }

    private string UndescribedCounterpart() => _namedByUnselected is not { } file ? ""
        : $" The SELECT clause of '{file.DisplayName}' in turn has no file description entry or sort-merge file description entry: write one file-name in both "
            + "entries, or give each file the entry it lacks.";

    /// <summary>Bind the FILE SECTION's FD records into the storage forest (they emit as Program fields, like
    /// WORKING-STORAGE), attach them to their <see cref="FileModel"/>, and model the shared record area: multiple
    /// <c>01</c>s under one FD occupy ONE area (ISO §2023:9.1.2), so each secondary record is synthesized as a REDEFINES of
    /// the first — the existing tier machinery then makes them alias one backing (the singular-pattern rule).</summary>
    internal void BindFileSection(Core.ProgramUnitContext program, CsNameScope rootNames)
    {
        var fs = program.dataDivision()?.fileSection();
        if (fs is null) return;
        _host.Symbols.Files.DeclareFileDescriptions(fs);
        _namedByUnselected = SelectOfTheUnselectedDescription(fs);
        foreach (var fd in fs.fileDescriptionEntry())
        {
            using var _ = Edition.At(fd);
            if (fd.fileName() is not { } fdName) continue;
            string name = fdName.GetText();
            var records = _host.DataEntries.BindEntries(fd.dataDescriptionEntry(), rootNames, EntrySection.File);
            if (_host.Symbols.IdentifyFile(fdName, report: true, NameReach.Own) is not { } file)
            {
                // ISO §2023:13.4.5.3 SR1 — "File-name-1 shall be specified in a file control entry." The model is still
                // built, so the entry's records resolve and the compile reports this one error rather than a
                // cascade of undefined names (otherwise it would compile clean and run I-O against an
                // empty assignment).
                Edition.Error(DiagnosticCatalog.FileDescriptionWithoutSelect, $"file description entry '{name}' names "
                    + "a file that no file control entry specifies; " + Edition.Edition.CiteRule(
                        fd.fileDescriptionClauses()?.fileDescriptionClause().Any(c => c.reportClause() is not null) == true
                            ? "§1985:XIII.2.3.3 SR2: \"Each report file described in the Data Division must be specified only once in "
                              + "the FILE-CONTROL paragraph.\""
                            : "§1985:VII.2.3.3 SR2 (§1985:VIII.2.3.3 SR2, §1985:IX.2.3.3 SR2): \"Each file-name in the Data Division must be "
                              + "specified only once in the FILE-CONTROL paragraph.\"",
                        "§2023:13.4.5.3 SR1: \"File-name-1 shall be specified in a file control entry.\"",
                        y2002: "§2002:13.3.4.2 SR1: \"File-name-1 shall be specified in a file control entry.\"",
                        y2014: "§2014:13.4.4.2 SR1: \"File-name-1 shall be specified in a file control entry.\"") + UndescribedCounterpart());
                file = new FileModel { CobolName = name, SelectName = name, WrittenName = CobolWordRule.WrittenSpelling(fdName, name), KindUndecided = true };
                _host.Symbols.Files.Declare(file, name, selected: false);
            }
            var clauses = fd.fileDescriptionClauses()?.fileDescriptionClause() ?? [];
            file.LinageWritten |= clauses.Any(c => c.linageClause() is not null);
            if (DescriptionRepeated(fdName, fd.Start, name, "file description entry", file, records))
            {
                foreach (var clause in clauses)
                    if (clause.reportClause() is { } repeated) RecordReportNames(repeated, file.RefusedReportNames);
                continue;
            }
            file.HasFd = true;
            file.DescriptionAt = Edition.Cursor;
            // The records' §2023:13.18.33.4 GR3 implicit redefinition is linked after TYPE and SAME AS composition, by
            // LinkImplicitRecordAreasPass: which records have a character window is not known before.
            foreach (var record in records) file.AddRecord(record);
            // §2023:13.4.5.3 SR5/SR7/SR8: the entry's format is decided ONCE, before any clause binds — from the SELECT's
            // organization and whether a REPORT clause is written ANYWHERE in the entry (SR2: any order). A clause
            // its format does not contain is refused and NOT bound.
            var format = FileDescriptionFormats.Of(file.Organization, clauses.Any(c => c.reportClause() is not null));
            foreach (var clause in clauses)
                if (!FileDescriptionClauseAdmitted(clause, format, file, name))
                {
                    if (clause.reportClause() is { } refused) RecordReportNames(refused, file.RefusedReportNames);
                }
                else if (clause.recordClause() is { } rc)
                    BindRecordClause(rc, file);   // RECORD VARYING / m TO n → FileModel.Varying (ISO §2023:13.18.43)
                else if (clause.blockContainsClause() is { } bcc)
                    BindBlockContainsClause(bcc, name, file);   // ISO §2023:13.18.10 — the integers are screened; the values are what the 1985 agreement rule compares
                else if (clause.codeSetClause() is { } cs)
                    BindCodeSetClause(cs, file);   // ISO §2023:13.18.13
                else if (clause.formatClause() is { } fmt)
                    BindFormatClause(fmt, file);   // ISO §2023:13.18.24 / §2002:13.16.22 — the kinds travel on FileModel.Format; its rules are ResolveRecordFormatPass's
                else if (clause.linageClause() is { } lc)
                    BindLinageClause(lc, file);   // LINAGE logical-page model → FileModel.Linage (ISO §2023:13.18.34)
                else if (clause.dataRecordsClause() is { } drc)
                    ScreenDataRecords(drc, records, name);   // §1985:VII.3.5.3 SR1
                else if (clause.valueOfClause() is { } voc)
                    CaptureValueOf(voc, file);   // §1985:VII.3.9.3 SR1, SR2, screened post-build
                else if (clause.labelRecordsClause() is { } lr)
                    CaptureLabelRecords(lr, file);   // §1985:VII.3.6.3 GR4, compared across an external connector's entries
                else if (clause.reportClause() is { } rep)
                    // REPORT(S) clause (ISO §2023:13.18.46): the FD hosts these reports — a report FILE (§2023:9.1.22,
                    // legally record-less). Names resolve to ReportModels post-build (ResolveReports).
                    RecordReportNames(rep, file.ReportNames);
                else if (clause.externalClause() is { } ext)
                {
                    // FD IS EXTERNAL (ISO §2023:13.18.22): one run-unit file connector + external record data (GR4a/GR4b),
                    // externalized under literal-1 or the FD's own file-name (GR5) — the ONE reading of the clause the
                    // data description entry shares (ExternalizedName.AsLiteralOf / ExternalClauseName.Of).
                    file.IsExternal = true;
                    file.ExternalName = ExternalClauseName.Of(
                        ExternalizedName.AsLiteralOf(ext, $"file '{name}'", _host.ReadConstant, Edition, _host.LiteralEnv), name);
                }
                else if (clause.globalClause() is not null)
                    // FD IS GLOBAL (ISO §2023:13.18.27.4 GR1): the file-name and record-names are global names, inherited by
                    // contained programs.
                    file.IsGlobal = true;
            // §2023:13.4.5.3 SR8 — "Format 3 is the file description entry for a report file. No record description
            // entries or constant entries shall be associated with the file description entry for a report file."
            // Asked after the clause loop because the REPORT clause may follow any other clause (a record asked about
            // earlier would compile, and a WRITE of it would inject a line into the report output).
            // Reported at the first of the entries, which is the forbidden text: the file description entry itself is legal.
            if (file.IsReportFile && fd.dataDescriptionEntry() is { Length: > 0 } entries)
            {
                using var forbidden = Edition.At(entries[0]);
                Edition.Error(DiagnosticCatalog.ReportFileRecordEntry, $"file description entry '{name}' specifies a "
                    + $"REPORT clause and has {entries.Length} record description or constant "
                    + $"entr{(entries.Length == 1 ? "y" : "ies")} subordinate to it — "
                    + Edition.Edition.CiteRule("§1985:XIII.3.2.3 SR4: \"No record description entries may follow the file description entry for a report file.\"",
                        "§2023:13.4.5.3 SR8: \"No record description entries or constant entries shall be associated with the file description entry for a report file.\"",
                        y2002: "§2002:13.3.4.2 SR7: \"No record description entries or constant entries shall be associated with the file description entry for a report file.\"",
                        y2014: "§2014:13.4.4.2 SR7: \"No record description entries or constant entries shall be associated with the file description entry for a report file.\"")
                    + " Remove them; the report's lines come from its REPORT SECTION description.");
            }
            // §2023:13.16.3 SR7's FD half — every WRITTEN record of an EXTERNAL / GLOBAL FD has a data-name
            // (EntryClausePlacement). Before the implied record, which is not written.
            ScreenFileRecordEntryNames(file);
            // ⛔ LAST, because it reads the RECORD, REPORT(S) and (via the SELECT) ORGANIZATION clauses: a file
            // description entry with NO record description entries still has a record area, and it is created
            // HERE rather than worked around at each of its consumers.
            if (file.Records.Count == 0) MaterializeImpliedRecord(file, name, rootNames);
        }

        // SD entries (ISO §2023:13.4.6): a sort-merge file's records bind through the SAME entry path as FD records —
        // they emit as Program fields and multi-01 records share ONE area (synthesized REDEFINES, ISO §2023:9.1.2).
        // The SD format admits only the record clause (§2023:13.4.6); DATA RECORDS is an obsolete '85 element DELETED
        // by ISO/IEC 1989:2002 — accepted-inert at 85 (every NIST SD writes it), rejected ≥2002.
        foreach (var sd in fs.sortMergeDescriptionEntry())
        {
            using var _ = Edition.At(sd);
            if (sd.fileName() is not { } sdNameCtx) continue;
            string sdName = sdNameCtx.GetText();
            var sdRecords = _host.DataEntries.BindEntries(sd.dataDescriptionEntry(), rootNames, EntrySection.File);
            if (_host.Symbols.IdentifyFile(sdNameCtx, report: true, NameReach.Own) is not { } sdFile)
            {
                // ISO §2023:13.4.6.3 SR1 — the SD twin of the FD arm above.
                Edition.Error(DiagnosticCatalog.FileDescriptionWithoutSelect, $"sort-merge file description entry "
                    + $"'{sdName}' names a file that no file control entry specifies; " + Edition.Edition.CiteRule(
                        "§1985:XI.2.3.3 SR1: \"Each sort or merge file described in the Data Division must be specified only once in "
                        + "the FILE-CONTROL paragraph.\"",
                        "§2023:13.4.6.3 SR1: \"File-name-1 shall be specified in a file control entry.\"",
                        y2002: "§2002:13.3.5.2 SR1: \"File-name-1 shall be specified in a file control entry.\"",
                        y2014: "§2014:13.4.5.2 SR1: \"File-name-1 shall be specified in a file control entry.\"") + UndescribedCounterpart());
                sdFile = new FileModel { CobolName = sdName, SelectName = sdName, WrittenName = CobolWordRule.WrittenSpelling(sdNameCtx, sdName), KindUndecided = true };
                _host.Symbols.Files.Declare(sdFile, sdName, selected: false);
            }
            if (DescriptionRepeated(sdNameCtx, sd.Start, sdName, "sort-merge file description entry", sdFile, sdRecords)) continue;
            sdFile.HasFd = true;
            sdFile.DescriptionAt = Edition.Cursor;
            sdFile.IsSortMerge = true;   // referenced only by SORT/MERGE/RELEASE/RETURN (§2023:13.4.6.3 SR3/SR4)
            // ⛔ The SD arm does NOT inherit §2023:13.4.5.3 SR3's permission to omit the record descriptions — that is a
            // FORMATS 1 AND 2 rule, and §2023:13.4.6.3 SR2 requires them here. A record-less SD would
            // compile and its SORT would announce itself a COMPILER GAP (COBOL1756, "SORT 'S1' without an SD
            // record — not implemented") before aborting the run unit: the compiler would apologise for the source's
            // error. It reads THIS entry's own records, so it needs nothing the clause loop below sets — unlike
            // the FD arm's MaterializeImpliedRecord, which reads the RECORD and REPORT(S) clauses and runs last.
            if (sdRecords.Count == 0)
                Edition.Error(DiagnosticCatalog.FileDescriptionRecordRequired, $"sort-merge file description entry "
                    + $"'{sdName}': one or more record description entries shall be associated with the sort-merge "
                    + "file description entry " + Edition.Edition.Cite(
                        "(§1985:XI.3.2.3 SR3) — a SORT or MERGE key is a data item within a record of this file, so there is "
                        + "nothing for the KEY phrase to name.",
                        "(ISO §2023:13.4.6.3 SR2) — a SORT or MERGE key is a data item within a "
                        + "record of this file (§2023:14.9.40.3 SR6a), so there is nothing for the KEY phrase to name.",
                        y2002: "(ISO §2002:13.3.5.2 SR2) — a SORT or MERGE key is a data item within a "
                        + "record of this file (§2002:14.8.36.2 SR6a), so there is nothing for the KEY phrase to name.",
                        y2014: "(ISO §2014:13.4.5.2 SR2) — a SORT or MERGE key is a data item within a "
                        + "record of this file (§2014:14.9.36.2 SR6a), so there is nothing for the KEY phrase to name."));
            foreach (var record in sdRecords) sdFile.AddRecord(record);   // linked as the FD's are, by LinkImplicitRecordAreasPass
            foreach (var clause in sd.sortMergeDescriptionClauses()?.sortMergeDescriptionClause() ?? [])
            {
                if (clause.recordClause() is { } rc)
                    BindRecordClause(rc, sdFile);
                else if (clause.dataRecordsClause() is { } drc)
                    ScreenDataRecords(drc, sdRecords, sdName);   // §1985:VII.3.5.3 SR1, the SD's own records
                // (The SD DATA RECORDS 0873 gate MIGRATED to the version-conformance pass parse-arm (VisitDataRecordsClause) — one
                // enforcement site covering FD AND SD via the shared grammar rule; P2.6 / Table-7 row 7.1.)
            }
        }
    }

    /// <summary>⛔ ISO §2023:8.4.2.1 — "<i>In order to use a resource, a statement shall contain a reference that
    /// uniquely identifies that resource</i>": a file-name has no qualifier, so a SECOND file description entry or sort-merge file
    /// description entry of one file-name (FD twice, SD twice, or an FD and an SD, in either order) leaves every reference to
    /// the file ambiguous. It is refused under <c>COBOL4250</c>, the refusal of a second declaration of a name
    /// that cannot be qualified; the entry FIRST IN SOURCE stands, whatever its kind (the FD loop runs before
    /// the SD loop, so the position, not the order of binding, decides), and the repeat is not attached (its records stay bound
    /// as storage, its clauses are not read). Which of the two describes <paramref name="file"/> is then undecided
    /// (<see cref="FileModel.KindUndecided"/>), and the repeat's <paramref name="records"/> answer to the file
    /// (<see cref="FileModel.RecordOfRepeatedEntry"/>), so nothing that names the file or a record of either entry is judged by
    /// the one that stands. The SELECT half is <c>COBOL2634</c>. Both arms of
    /// <see cref="BindFileSection"/> ask it before they attach.</summary>
    private bool DescriptionRepeated(
        Core.FileNameContext written, Antlr4.Runtime.IToken entryStart, string name, string entry, FileModel file, IReadOnlyList<DataItem> records)
    {
        if (!_host.Symbols.Files.DescribedEarlier(written, entryStart)) return false;
        Edition.Error(DiagnosticCatalog.SpecialNameDeclaredTwice,
            $"the file-name '{name}' is described a second time by this {entry} — no qualifier can tell the two descriptions "
            + $"apart, so no reference to the file could uniquely identify one ({EditionInfo.Designated(Edition.Edition.Citation())}); the first stands");
        file.KindUndecided = true;
        foreach (var record in records) file.RecordOfRepeatedEntry(record);
        return true;
    }

    /// <summary>The report-names <paramref name="clause"/> writes join <paramref name="names"/>, each at its own position, where the rules of
    /// the correspondence between REPORT clauses and report description entries report (<c>ReportResolver</c>).</summary>
    private void RecordReportNames(Core.ReportClauseContext clause, List<ReportClauseName> names)
    {
        foreach (var rn in clause.reportName())
        {
            using var at = Edition.At(rn);
            var clauseName = new ReportClauseName(rn.GetText(), Edition.Cursor);
            names.Add(clauseName);
            _reportNamesWritten[clauseName] = rn;
        }
    }

    /// <summary>Whether one written FD clause belongs in this entry, reporting it when it does not.
    /// Two rules, both keyed on facts decided before the clause loop: the §2023:13.4.5.2 format's clause list
    /// (<see cref="FileDescriptionFormats"/>, COBOL2604 — including the file control entry's clauses, which no
    /// FD format contains) and §2023:13.4.5.3 SR4's LINE SEQUENTIAL ban on BLOCK CONTAINS and RECORD CONTAINS
    /// (COBOL2605). A clause of another kind of file's entry leaves the file's kind undecided (<see cref="FileModel.KindUndecided"/>):
    /// the program may mean the clause and not the ORGANIZATION it wrote. The <c>unrecognizedDataClause</c> error production has no row and is admitted here: its own pass
    /// refuses it by name (COBOL1970).</summary>
    private bool FileDescriptionClauseAdmitted(
        Core.FileDescriptionClauseContext clause, FileDescriptionFormat format, FileModel file, string fdName)
    {
        if (FileDescriptionFormats.RowOf(clause) is not { } row) return true;
        using var _ = Edition.At(clause);
        if (row.HomeEntry is not null)
        {
            Edition.Error(DiagnosticCatalog.FileDescriptionClauseFormat, $"the {row.Name} ({WrittenSource.Of(clause)}) is "
                + $"written in the file description entry for '{fdName}', but it is a clause of "
                + $"{FileDescriptionFormats.HomeEntryOf(Edition.Edition, row, format, file.Organization)}, and no "
                + $"{EditionInfo.Designated(FileDescriptionFormats.FormatCitation(Edition.Edition, format, file.Organization))} file description "
                + "format contains it — write it in the SELECT entry for "
                + $"'{fdName}'. It is not bound here, so it has no effect on the file.");
            return false;
        }
        if ((row.FormatsIn(Edition.Edition) & format) == 0)
        {
            file.KindUndecided = true;
            Edition.Error(DiagnosticCatalog.FileDescriptionClauseFormat, $"the {row.Name} ({WrittenSource.Of(clause)}) is not "
                + $"a clause of {FileDescriptionFormats.Caption(Edition.Edition, format, file.Organization)} of the file description entry: file "
                + $"'{fdName}' is {file.OrganizationFace(Edition.Edition)}"
                + (format == FileDescriptionFormat.Report ? ", and its entry specifies a REPORT clause" : "")
                + $", and {FileDescriptionFormats.BindingRule(Edition.Edition, format, file.Organization)}. "
                + $"{FileDescriptionFormats.FormatCitation(Edition.Edition, format, file.Organization)} prints that format with only "
                + $"the {FileDescriptionFormats.Admitted(Edition.Edition, format)}.");
            return false;
        }
        // §2023:13.4.5.3 SR4 (FORMATS 1 AND 3 — the formats a LINE SEQUENTIAL file can be written in): "neither the
        // BLOCK CONTAINS clause nor the RECORD CONTAINS clause shall be specified". RECORD CONTAINS is the record
        // clause's Format 1 and Format 3 (§2023:13.18.43.2, the arms spelled RECORD CONTAINS); the VARYING arm stays
        // legal, as §2023:14.9.51.4 GR22 describes a line sequential file whose RECORD clause has the DEPENDING phrase.
        // The subject is the WRITTEN phrase: a file made line sequential by RECORD DELIMITER IS LINE-SEQUENTIAL writes no
        // such phrase, so a BLOCK CONTAINS clause stays as inert as on any sequential file, and a RECORD CONTAINS
        // integer TO integer clause stays its variable-length format 3.
        if (file.LineSequentialPhraseWritten
            && (clause.blockContainsClause() is not null || clause.recordClause() is { } rc && rc.VARYING() is null))
        {
            Edition.Error(DiagnosticCatalog.LineSequentialBlockOrRecordContains, $"file '{fdName}' is LINE SEQUENTIAL "
                + $"and its file description entry specifies {WrittenSource.Of(clause)} — ISO §2023:13.4.5.3 SR4: \"If the LINE "
                + "SEQUENTIAL phrase of the ORGANIZATION clause … is specified neither the BLOCK CONTAINS clause nor "
                + "the RECORD CONTAINS clause shall be specified.\" A line sequential record ends at its line "
                + "delimiter; remove the clause (RECORD IS VARYING remains available).");
            return false;
        }
        return true;
    }

    /// <summary>ISO §2023:14.9.30.4 GR6's IMPLIED record description, made a REAL record at bind time.
    /// <para>§2023:13.4.5.3 SR3 expressly contemplates a file description entry with no record description entries —
    /// "When no record description entries are specified: a) a RECORD clause shall be specified …" — and SR7
    /// confines the <i>one or more record description entries</i> requirement to INDEXED files, so a sequential or
    /// relative FD written without a level-01 is legal source. GR6 then says what its record area IS: a READ INTO
    /// on such a file "proceeds as though there were one record description entry describing an alphanumeric group
    /// item of the maximum size established by the RECORD clause". This method materializes exactly that entry —
    /// an unnamed level-01 group over one FILLER of the RECORD clause's maximum size.</para>
    /// <para>⛔ IT IS SYNTHESIZED HERE, NOT WORKED AROUND AT THE CONSUMERS, and that is the whole fix. Before it,
    /// <see cref="FileModel.AreaRecord"/> answered null and FIVE consumers each carried their own null arm:
    /// <c>FileRegistrationEmitter.EmitFileRegistration</c> registered the connector only when the FD hosted a REPORT,
    /// <c>KeyedIoEmitter.EmitRegistration</c> returned outright, and the READ record-area store and implicit INTO
    /// move were both guarded on it — so every I-O verb on a legal record-description-less file either aborted the
    /// run unit ("file connector … was never registered") or, had registration alone been repaired, would have
    /// read '00' and left identifier-1 unchanged. With the record real, registration, the area store and the INTO
    /// move all fall out of the ordinary path, for BOTH organizations, from ONE place.</para>
    /// <para>A GROUP and not an elementary PIC X(n): the distinction is observable. §2023:14.9.25.4 makes a MOVE whose
    /// sending operand is a group item a group (alphanumeric) move, so <c>READ … INTO</c> a numeric receiver copies
    /// bytes; an elementary alphanumeric sender would instead convert. GR6 says "group item", so a group it is.</para>
    /// <para>The record is kept OFF the symbol table's data-names: the entry is IMPLIED, so it has no record-name and the
    /// program cannot reference it (which is also why §2023:13.4.5.3 SR3 b/c require the FILE … FROM and INTO phrases on
    /// the verbs). It IS on <see cref="ForestSlice.Roots"/>, because it is real storage that has to emit.</para></summary>
    private void MaterializeImpliedRecord(FileModel file, string fdName, CsNameScope rootNames)
    {
        // §2023:13.4.5.3 SR8: "No record description entries or constant entries shall be associated with the file
        // description entry for a report file." — a report file's area is the report engine's line, and
        // §2023:13.18.43.3 SR1 excludes it from the RECORD-clause requirement by name. Nothing to synthesize.
        if (file.IsReportFile) return;
        // An entry whose REPORT clause was refused (a relative or indexed file) is not asked for the record descriptions the clause bars.
        if (file.RefusedReportNames.Count > 0)
        {
            file.RecordLessEntryRefused = true;
            return;
        }
        // ⛔ THE PERMISSION TO OMIT THE RECORD DESCRIPTIONS IS COBOL-2002's. 1985 states the
        // requirement with no exception in each of its three file modules — §1985:VII.3.2.3 SR3 (sequential),
        // §1985:VIII.3.2.3 SR3 (relative), §1985:IX.3.2.3 SR3 (indexed): "One or more record description entries
        // must follow the file description entry." — so a RECORD clause does not stand in for one, and COBOL1836's
        // repair (write a RECORD clause) is not offered: the FD is refused before it is asked.
        if (Edition.Edition.FileDescriptionNeedsRecordDescription)
        {
            string module = file.Organization switch
            {
                FileOrganization.Relative => "VIII",
                FileOrganization.Indexed => "IX",
                _ => "VII",
            };
            Edition.Error(DiagnosticCatalog.FileDescriptionRecordRequired, $"file description entry '{fdName}': "
                + $"no record description entry follows it; §1985:{module}.3.2.3 SR3: \"One or more record description "
                + "entries must follow the file description entry.\" Write the file's record description entries "
                + "after the FD.");
            file.RecordLessEntryRefused = true;
            return;
        }
        // §2023:13.4.5.3 SR7 withdraws SR3's permission for an INDEXED file. Rejecting is the whole repair: a prime
        // RECORD KEY has to be locatable in a record image (§2023:12.4.5.12.3 SR2), which is why the emitter's
        // fallback for an unlocatable key was a run-time abort — the compiler announcing the SOURCE's error.
        if (file.Organization == FileOrganization.Indexed)
        {
            Edition.Error(DiagnosticCatalog.FileDescriptionRecordRequired, $"file description entry '{fdName}': "
                + "for an indexed file, one or more record description entries shall be associated with the file "
                + "description entry (ISO §2023:13.4.5.3 SR7) — §2023:13.4.5.3 SR3's permission to omit them is withdrawn "
                + "here, because the prime RECORD KEY shall reference a data item within a record description "
                + "entry associated with this file (§2023:12.4.5.12.3 SR2).");
            file.RecordLessEntryRefused = true;
            return;
        }
        // "the maximum size established by the RECORD clause" (§2023:14.9.30.4 GR6): format 1's integer-1, format 3's
        // integer-5, or format 2's integer-3. A format-2 clause with no TO phrase establishes none — §2023:13.18.43.4
        // GR10 defers to "the greatest number of bytes described for a record in that file" and this file
        // describes none — and neither does an absent clause, which §2023:13.4.5.3 SR3a / §2023:13.18.43.3 SR1 forbid.
        int? max = file.RecordClause?.Upper;   // the one reading of the clause's upper operand, in all three formats
        if (max is not > 0)
        {
            file.RecordLessEntryRefused = true;
            if (file.RecordClauseRefused) return;   // the clause is written and its integer was refused there
            Edition.Error(DiagnosticCatalog.RecordLessFdNoRecordSize, $"file description entry '{fdName}': it "
                + "specifies no record description entries, so a RECORD clause establishing a maximum record size "
                + "shall be specified (ISO §2023:13.4.5.3 SR3 a / §2023:13.18.43.3 SR1) — §2023:14.9.30.4 GR6 sizes this file's "
                + "implied record description by \"the maximum size established by the RECORD clause\", and "
                + $"{(max is null ? "no clause here establishes one" : $"the maximum established here is {max}")}. "
                + "Write RECORD CONTAINS n CHARACTERS, or RECORD IS VARYING IN SIZE TO n CHARACTERS.");
            return;
        }
        var record = new DataItem
        {
            Level = 1,
            DeclaredAt = Edition.Cursor,
            CobolName = null,   // implied, so unnamed and unreferenceable — never RegisterName'd
            ClrName = CsNames.Allocate($"_impliedRecord{DataItem.Sanitize(fdName)}", rootNames),
            IsImpliedRecord = true,   // real storage, but no record description entry: WrittenRecords leaves it out
        };
        record.Uid = _host.TakeUid();
        record.RootSection = EntrySection.File;   // §2023:14.9.30.4 GR6's implied record is a FILE SECTION record
        var area = new DataItem
        {
            Level = 2,
            DeclaredAt = Edition.Cursor,
            CobolName = null,
            ClrName = $"_filler{_host.TakeFillerOrdinal()}",
            Pic = new PicInfo(PicCategory.Alphanumeric, Usage.Display, Length: max.Value, Digits: 0, Scale: 0,
                Signed: false),
            Parent = record,
        };
        area.Uid = _host.TakeUid();
        record.AddMember(area);
        _host.State.Forest.AddRoot(record);
        // The implied record description (§2023:14.9.30.4 GR6) is the standard's, declared here: its entries are made here too.
        _host.Symbols.DataNames.EnterDataItem(record);
        _host.Symbols.DataNames.EnterDataItem(area);
        file.AddRecord(record);
    }

    /// <summary>Bind a RECORD clause's variable-length forms into <see cref="FileModel.Varying"/> (ISO §2023:13.18.43:
    /// <c>RECORD IS VARYING [FROM m] [TO n] [DEPENDING ON d]</c> and <c>RECORD CONTAINS m TO n</c> describe
    /// variable-length records; the fixed Format-1 <c>RECORD CONTAINS n</c> leaves it null). Shared by the FD and
    /// SD loops — ONE binding for the clause. The DEPENDING operand is a qualified-data-name like every other
    /// clause operand (<see cref="DataNameOperands.ClauseDataName"/>) and resolves post-build in <see cref="ResolveFiles"/>; it
    /// does not keep only the base word: that would bind another item of that name for a qualified one.</summary>
    private void BindRecordClause(Core.RecordClauseContext rc, FileModel file)
    {
        // ⛔ The clause's OWN position, captured here for §2023:13.18.43.3's syntax rules, which are screened
        // post-build by RecordClauseRules (SR3/SR4 compare against §2023:13.18.43.4 GR8 byte counts over a forest
        // that is not complete yet). The RecordKeyAt pattern; set for EVERY format, on BOTH the FD and SD arms,
        // because it is set HERE and not at the two call sites.
        using var _ = Edition.At(rc);
        file.RecordClauseAt = Edition.Cursor;
        string recWhere = $"file '{file.DisplayName}' RECORD clause";
        if (rc.VARYING() is null && rc.TO() is null)
        {
            // The fixed Format-1 RECORD CONTAINS integer-1 (ISO §2023:13.18.43.2). It SIZES THE FILE — §2023:13.18.43.4
            // GR6: "Integer-1 specifies the number of bytes contained in each record in the file" — through
            // FileModel.RecordWidth, for an FD and an SD alike, and a report file's line width
            // prefers it (REPORT_WRITER_DESIGN §4).
            // A constant-name stands for integer-1 (§2023:13.10.3 SR2) and is read by the ONE integer-n reader; a refused
            // one is reported there and leaves the width unset, so it cascades into no size diagnostic.
            if (rc.integerOperand() is { Length: > 0 } fixedOps)
                file.RecordClauseRefused = (file.RecordContains = _host.IntegerOperands.IntegerOperandValue(fixedOps[0], recWhere)) is null;
            return;
        }
        var lits = rc.integerOperand();
        int? lo = lits.Length > 0 ? _host.IntegerOperands.IntegerOperandValue(lits[0], recWhere) : null;
        int? hi = lits.Length > 1 ? _host.IntegerOperands.IntegerOperandValue(lits[1], recWhere) : null;
        file.RecordClauseRefused = lits.Length > 0 && lo is null || lits.Length > 1 && hi is null;
        if (rc.TO() is not null && lits.Length == 1) { hi = lo; lo = null; }
        WrittenDataName? dep = null;
        Editions.DiagnosticCursor depAt = default;
        if (rc.dataReference() is { } d)
        {
            dep = _host.DataNameOperands.ClauseDataNameSubscripted(d, "RECORD DEPENDING ON", SubscriptedClauseOperand.RecordDependingOn,
                _host.DataNameOperands.OperandSubscriptRule("", "", "", "")).Name;
            DependingWritten[file] = d;
            // The OPERAND's own position, inside the clause cursor pushed at the method top.
            using var _dep = Edition.At(d);
            depAt = Edition.Cursor;
        }
        // FORMAT 2 vs FORMAT 3: the WORD VARYING is the discriminator, and it is load-bearing — §2023:13.18.43.4 GR16
        // (the READ/RETURN INTO sending size) sits under the FORMAT 2 heading and §2023:14.9.30.4 GR4b designates
        // the implied move an alphanumeric group move only for a RECORD IS VARYING clause.
        bool varyingClause = rc.VARYING() is not null;
        file.Varying = new VaryingRecordInfo(lo, hi, dep, VaryingClause: varyingClause)
        {
            DependingAt = depAt,
            // Format 3's integers bound a WRITE/REWRITE only where the edition states GR19 (2002 on).
            BoundsEnforced = varyingClause
                || DialectBehaviors.IsActive(DialectBehavior.RecordContainsRangeBindsRecordSize, Edition.DialectLevel),
        };
    }

    /// <summary>Screen a BLOCK CONTAINS clause's integers (ISO §2023:13.18.10.2: <c>BLOCK CONTAINS [integer-1 TO] integer-2
    /// {CHARACTERS | RECORDS}</c>). The clause models nothing — the physical block is implementor-defined — but each
    /// <c>integer-n</c> is an operand a constant-name may stand for (§2023:13.10.3 SR2), and a constant that is not an integer,
    /// is zero or is undefined is the program's error whether or not the clause changes the I-O, so each goes through
    /// THE integer-n reader like every other position. The pair is ORDERED from COBOL-2002: §2023:13.18.10.3 SR1. At COBOL-85
    /// it may be equal but not inverted: §1985:VII.3.3.3 GR4 makes integer-1 the minimum and integer-2 the maximum size of the
    /// physical record, and a minimum above the maximum describes no physical record (kb/Work PB7375).</summary>
    private void BindBlockContainsClause(Core.BlockContainsClauseContext bc, string fileName, FileModel file)
    {
        using var _ = Edition.At(bc);
        var values = new List<long?>();
        foreach (var operand in bc.integerOperand())
            values.Add(_host.IntegerOperands.IntegerOperandValue(operand, $"file '{fileName}' BLOCK CONTAINS clause"));
        // ⛔ §2023:13.18.10.3 SR1 — "If integer-1 is specified, integer-2 shall be greater than integer-1." The ORDERED-PAIR
        // rule RECORD CONTAINS / RECORD IS VARYING already states for their pairs (RecordClauseRules, SR5 / SR9), under
        // the same code: equal bounds break it as surely as inverted ones. An operand whose reading was
        // refused (null) is already reported, so the pair is judged only when both are known.
        // The rule is the 2002 text's (§2002:13.16.10.2 SR1) and every later edition's; the 1985 clause has NO syntax rules
        // (§1985:VII.3.3.1 – .3) and says only that the two integers "refer to the minimum and maximum size of the physical
        // record, respectively" (§1985:VII.3.3.3 GR4), so at --std 85 equal bounds translate (a physical record of one size),
        // and an inverted pair does not: it names a minimum larger than its maximum, a size no physical record has.
        if (values is [{ } integer1, { } integer2])
        {
            if (DialectBehaviors.IsActive(DialectBehavior.BlockContainsRangeOrdered, Edition.DialectLevel))
            {
                if (integer2 <= integer1)
                    Edition.Error(DiagnosticCatalog.FileClauseSizeRange, $"file '{fileName}': the BLOCK CONTAINS clause states "
                        + $"{integer1} TO {integer2}; integer-2 shall be greater than integer-1 ("
                        + Edition.Edition.CiteRuleFrom2002("§2002:13.16.10.2 SR1", "§2023:13.18.10.3 SR1", y2014: "§2014:13.18.10.2 SR1") + ")");
            }
            else if (integer2 < integer1)
                Edition.Error(DiagnosticCatalog.FileClauseSizeRange, $"file '{fileName}': the BLOCK CONTAINS clause states "
                    + $"{integer1} TO {integer2}; integer-1 and integer-2 are the minimum and maximum size of the physical record "
                    + "(§1985:VII.3.3.3 GR4), and a minimum of " + integer1 + " exceeds a maximum of " + integer2);
        }
        // §1985:VII.3.3.3 GR5: an external connector's BLOCK CONTAINS clauses "must have the same value for integer-1 and integer-2".
        if (values.All(v => v is not null))
        {
            // The unit is part of the value for the later editions' rule, "the same minimum and maximum size of the physical record" (§2023:13.4.5.4 GR2a).
            string block = string.Join("..", values) + (bc.RECORDS() is null ? "" : FileDescriptionIdentity.BlockInRecords);
            file.FdClauses[FdClause.Block] = new(block, block, Edition.Cursor);
        }
    }

    /// <summary>Bind a LINAGE clause into <see cref="FileModel.Linage"/> (ISO §2023:13.18.34: <c>LINAGE IS
    /// {data-name-1 | integer-1} LINES [WITH FOOTING AT {data-name-2 | integer-2}] [LINES AT TOP
    /// {data-name-3 | integer-3}] [LINES AT BOTTOM {data-name-4 | integer-4}]</c>). Each operand is a fixed
    /// literal (GR6a) or a data-name (GR6b — read at the evaluation points), resolved post-build by
    /// <see cref="ResolveLinage"/>. Absent FOOTING/TOP/BOTTOM phrases stay null (GR1 — margins zero; no footing
    /// ⇒ no end-of-page condition independent of page overflow).
    /// <para>⛔ A DATA-NAME OPERAND KEEPS ITS WHOLE WRITTEN REFERENCE. It does not keep only
    /// <c>d.cobolWord()?.GetText()</c> — the FIRST word — "the FILE STATUS capture pattern", which is wrong
    /// wherever the name can be QUALIFIED: §2023:13.18.34.2 prints <i>data-name-1</i>, a qualified-data-name
    /// (§2023:8.4.2.2.2 Format 1), so <c>LINAGE IS SZ OF GRP-B LINES</c> is legal and — with two SZs — the only legal
    /// spelling, and dropping the IN/OF qualifier would bind the first same-named item instead. The whole
    /// logical page would then be built on another item's value with no diagnostic at any stage (EOP / LINAGE-COUNTER 1
    /// where the standard requires NO-EOP / 5). The special-register
    /// alternative names no data item; <see cref="DataNameOperands.KeyReference"/> refuses that spelling outright.</para></summary>
    private void BindLinageClause(Core.LinageClauseContext lc, FileModel file)
    {
        LinageOperand Operand(Core.DataReferenceContext? d, Core.IntegerLiteralContext? i)
        {
            if (i is not null)
            {
                // A literal operand keeps its cursor too: §2023:13.18.34.3 SR3 reports AT integer-2 (ResolveLinage).
                using var lit = Edition.At(i);
                return new LinageOperand(WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(i), null)
                    { At = Edition.Cursor, Refused = WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.ValueRefused(i, Edition.DialectLevel) };
            }
            // "data-name-1 or integer-1": a bare word that names a CONSTANT is the integer-1 arm — the parse cannot tell
            // it from a data-name (§2023:13.10.3 SR2) — and the constant's integer is a literal operand
            // from here on (§2023:13.18.34.3 SR3 and GR6a read it as the written literal).
            if (_host.Constants.ConstantOf(d!) is not null)
            {
                using var cst = Edition.At(d!);
                int? constant = _host.IntegerOperands.ConstantOperandValue(d!, "LINAGE clause operand");
                return new LinageOperand(constant ?? IntegerOperandConstants.RecoveredIntegerOperand, null) { At = Edition.Cursor, Refused = constant is null };
            }
            var (name, _) = _host.DataNameOperands.ClauseDataNameSubscripted(d!, "LINAGE clause operand", SubscriptedClauseOperand.Linage,
                _host.DataNameOperands.OperandSubscriptRule("", "", "\"Data-name-1, data-name-2, data-name-3, and data-name-4 shall not be subscripted\" (ISO §2014:13.18.34.2 SR1)", "\"Data-name-1, data-name-2, data-name-3, and data-name-4 shall not be subject to any OCCURS clauses\" (ISO §2023:13.18.34.3 SR1)"));
            using var _ = Edition.At(d!);
            return new LinageOperand(null, name) { Written = d, At = Edition.Cursor };
        }
        file.Linage = new LinageInfo(
            Operand(lc.dataReference(), lc.integerLiteral()),
            lc.linageFootingPhrase() is { } f ? Operand(f.dataReference(), f.integerLiteral()) : null,
            lc.linageLinesAtTopPhrase() is { } t ? Operand(t.dataReference(), t.integerLiteral()) : null,
            lc.linageLinesAtBottomPhrase() is { } b ? Operand(b.dataReference(), b.integerLiteral()) : null);
    }

    /// <summary>⛔ THE ONE LINKER of each file's implicitly shared record area — §2023:13.18.33.4 GR3: "Multiple level 1
    /// entries subordinate to a FD or SD entry represent implicit redefinitions of the same area". Every record
    /// with a CHARACTER WINDOW becomes an implicit redefinition of the first such record (the one loop serves the FD
    /// and SD arms). An OUT-OF-LINE record (<see cref="RecordLayout.IsOutOfLineRecord"/> — a
    /// dynamic-length record, a variable-length group, a pointer-class record) is NOT linked: it has no window
    /// over the character area (§2023:8.5.1.10.3 lets its storage be "located elsewhere"; a pointer has no character
    /// image, CONFORMANCE.md A.1 item 216), and it shares the area at the transfer boundary instead
    /// (<see cref="FileModel.OutOfLineRecords"/> — determination D-FRA). Linking it keeps such an FD from being
    /// staged loud as COBOL0899: the class model has no shape for a member without a window.
    /// <para>⛔ ASKED OF THE COMPOSED RECORD: a record whose description comes through a TYPE or SAME AS
    /// clause (<c>01 RP TYPE PTR-T.</c>) has it only once the composition has run, "as though the data description identified
    /// by type-name-1 had been coded in place" (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1), so the linker runs in
    /// <see cref="Passes.LinkImplicitRecordAreasPass"/>, never while the FD binds: asked then, a TYPE-declared pointer record
    /// would have no PICTURE category yet, be linked into the class and be staged COBOL0899.</para>
    /// <para>Then every record-area SAME clause (<see cref="LinkSameRecordArea"/>), over the files' character anchors this
    /// walk settled.</para></summary>
    internal void LinkRecordAreas()
    {
        foreach (var file in _host.State.Files.Declared) LinkImplicitRecordArea(file);
        var linked = new HashSet<SameClause>(ReferenceEqualityComparer.Instance);
        foreach (var file in _host.State.Files.Declared)
            foreach (var clause in file.SameClauses)
                if (clause.Kind == SameClauseKind.RecordArea && linked.Add(clause))
                    LinkSameRecordArea(clause);
    }

    /// <summary>One FD's or SD's records, each with a character window linked to the first (§2023:13.18.33.4 GR3).</summary>
    private static void LinkImplicitRecordArea(FileModel file)
    {
        if (file.CharacterAnchor is not { } anchor) return;
        foreach (var record in file.Records)
            if (!ReferenceEquals(record, anchor) && record.RedefinesTarget is null
                && !RecordLayout.IsOutOfLineRecord(record))
                record.SetRedefinition(anchor, RedefinitionKind.ImplicitFileRecord);
    }

    /// <summary>Bind an FD FORMAT clause (ISO §2023:13.18.24; ISO/IEC 1989:2002 §13.16.22). BIT, CHARACTER and NUMERIC sit inside choice
    /// indicators, so any non-empty combination is legal in any order, each at most once (§2023:5.2.6.4 — the ONE reader,
    /// <see cref="ChoiceIndicators"/>); DATA is an optional word. The clause's syntax rules ask about the entry's RECORD
    /// descriptions (SR1 - SR3) and the RECORD clause (§2023:13.4.5.3 SR6), which are settled later, so they are
    /// <c>ResolveRecordFormatPass</c>'s.</summary>
    private void BindFormatClause(Core.FormatClauseContext fmt, FileModel file)
    {
        using var _ = Edition.At(fmt);
        var kinds = WiseOwl.Cobol.Runtime.IO.RecordFormatKinds.None;
        foreach (var (written, kind, word) in new[]
        {
            (fmt.BIT().Length, WiseOwl.Cobol.Runtime.IO.RecordFormatKinds.Bit, "BIT"),
            (fmt.CHARACTER().Length, WiseOwl.Cobol.Runtime.IO.RecordFormatKinds.Character, "CHARACTER"),
            (fmt.NUMERIC().Length, WiseOwl.Cobol.Runtime.IO.RecordFormatKinds.Numeric, "NUMERIC"),
        })
        {
            ChoiceIndicators.AtMostOnce(Edition, written, $"file '{file.DisplayName}' FORMAT", $"the {word} alternative",
                Edition.Edition.CiteRuleFrom2002("§2002:13.16.22.1", "§2023:13.18.24.2", y2014: "§2014:13.18.24.1"),
                ConstructRegistry.Row(Constructs.FormatClause2002));
            if (written > 0) kinds |= kind;
        }
        file.Format = kinds;
        file.FormatAt = Edition.Cursor;
    }

    /// <summary>Bind an FD CODE-SET clause (ISO §2023:13.18.13):
    /// both formats — <c>IS alphabet-name-1 [alphabet-name-2]</c> and the FOR ALPHANUMERIC /
    /// FOR NATIONAL phrases (one or both, any order, each at most once — §2023:5.2.6.4). SR1/SR2: each name shall
    /// reference an alphabet defining a coded character set of its class (a LOCALE alphabet is COBOL1669 through
    /// the ONE resolver; a class mismatch or an undeclared name is COBOL1672). SR3: with record description
    /// entries and no SELECT WHEN, one class only, every elementary item of that usage, signed items SIGN SEPARATE.
    /// GR2/GR6: the on-medium coded character set, decided by <see cref="CodedCharacterSet.Medium"/> — the ONE
    /// classifier, so this binder names no set. <c>Identity</c> (NATIVE; UTF-16 on the D-N1 substrate — the
    /// whole-channel identity sets) converts as the identity and is CLAIMED, and nothing is emitted for it.
    /// <c>Translated</c> (an implementor code-name whose GR7 i correspondence with the native set is a
    /// single-byte code — EBCDIC, kb/Work PB793 — and the ISO/IEC 646 sets STANDARD-1/2 (GR7 c) and the ASCII
    /// code-name, whose identity correspondence covers only 128 characters) is CLAIMED and
    /// carried to the connector, which applies GR6 a/b at the medium boundary and refuses, at the WRITE or
    /// REWRITE, a record character outside the set. <c>National</c> (UCS-4, UTF-8) is carried to the connector too, once
    /// <c>CheckCodeSetRecordItemsPass</c> has seen that the file's records can be converted whole. <c>NotProvided</c> (a literal-phrase
    /// alphabet's remapped ordinals) is the DOCUMENTED A.3
    /// item 27 non-support (COBOL1672 — "dependent upon a device capable of supporting the specified code";
    /// CONFORMANCE.md DOC-A.3-27), never a silent identity.</summary>
    private void BindCodeSetClause(Core.CodeSetClauseContext cs, FileModel file)
    {
        using var _ = Edition.At(cs);
        var (alnumWord, natWord) = ChoiceIndicators.AlphabetPair(Edition, cs.codeSetForPhrase(),
            f => f.NATIONAL() is not null, f => f.cobolWord(), cs.cobolWord(),
            $"file '{file.DisplayName}' CODE-SET", new("13.18.13.2", "13.18.13.1", "13.16.13.1"), ConstructRegistry.Row(Constructs.CodeSetNational2002));
        string? alnumName = alnumWord is null ? null : WrittenSource.Of(alnumWord);
        string? natName = natWord is null ? null : WrittenSource.Of(natWord);
        var alnumSet = alnumWord is null ? null : _host.SpecialNames.CodedCharacterSetOf(alnumWord, $"CODE-SET {alnumName}",
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.13.2 SR1", "§2023:13.18.13.3 SR1", "§2014:13.18.13.2 SR1")
                + " — alphabet-name-1 shall reference an alphabet that defines an alphanumeric coded character set");
        var natSet = natWord is null ? null : _host.SpecialNames.CodedCharacterSetOf(natWord, $"CODE-SET {natName}",
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.13.2 SR2", "§2023:13.18.13.3 SR2", "§2014:13.18.13.2 SR2")
                + " — alphabet-name-2 shall reference an alphabet that defines a national coded character set");
        if (alnumName is not null && alnumSet is null || natName is not null && natSet is null) return;
        if (alnumSet is { National: true })
        {
            Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET {alnumName}: alphabet-name-1 shall "
                + "reference an alphabet that defines an ALPHANUMERIC coded character set — this alphabet is defined "
                + "FOR NATIONAL (ISO §2023:13.18.13.3 SR1)");
            return;
        }
        if (natSet is { National: false })
        {
            Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET {natName}: alphabet-name-2 shall "
                + "reference an alphabet that defines a NATIONAL coded character set — this alphabet is alphanumeric "
                + "(ISO §2023:13.18.13.3 SR2)");
            return;
        }
        // SR3 — "one class only" when record description entries are associated and no SELECT WHEN clause is specified: a fact about the
        // entries' SELECT WHEN clauses, which this FD walk has not bound, so it is CheckCodeSetRecordItemsPass's (it reads CodeSetBothAlphabets).
        file.CodeSetBothAlphabets = alnumName is not null && natName is not null;
        // GR2/GR6 — which conversion the set asks for. ONE question, asked of the SET (CodedCharacterSet.Medium)
        // rather than answered from a list of phrase names here: an identity correspondence over the whole
        // one-byte channel converts byte-for-byte and needs nothing; a single-byte code whose correspondence this
        // processor has (§2023:12.3.7.4 GR7 c / GR7 i — including ISO/IEC 646's 128-character identity, which the
        // connector needs in order to REFUSE what the set lacks) is carried to the connector,
        // which replaces each character per GR6 a/b; a set whose
        // medium form is neither is the documented A.3 item 27 non-support — refused loudly, never a silent
        // identity (that would be a wrong answer for an EBCDIC-shaped alphabet).
        foreach (var (set, name) in new[] { (alnumSet, alnumName), (natSet, natName) })
        {
            if (set is null) continue;
            if (set.Medium is CodeSetMedium.NotProvided && !Edition.Edition.CodeSetAdmitsLiteralAlphabet && set.Table is not null)
                // §1985:VII.3.4.3 SR2 refuses a literal-phrase alphabet as a SYNTAX rule; the A.3 item 27 non-support is the
                // later editions' reading of it (a 1985 alphabet has no UTF-8 / UCS-4 phrase, so this is the only 85 arm).
                Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET {name}: the alphabet-name clause it references "
                    + "specifies the literal phrase; §1985:VII.3.4.3 SR2: \"The alphabet-name clause referenced by the CODE-SET "
                    + "clause must not specify the literal phrase.\" Name an alphabet defined by STANDARD-1, STANDARD-2, NATIVE or "
                    + "an implementor-name");
            else if (set.Medium is CodeSetMedium.NotProvided)
                Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET {name}: the {set.Phrase} coded "
                    + "character set has no representation on the medium that WiseOwl COBOL provides, so the clause's conversion "
                    + $"cannot be done ({Edition.Edition.Cite("§1985:C.3 item 8", "Annex A §2023:A.3 item 27", y2002: "Annex B §2002:B.3 item 11", y2014: "Annex A §2014:A.3 item 21")} ; "
                    + "the conformance statement, DOC-A.3-27). The code sets provided on a medium are NATIVE, STANDARD-1, STANDARD-2, UCS-4, UTF-8, UTF-16 and "
                    + "the ASCII and EBCDIC code-names");
            else if (set.Medium is CodeSetMedium.Translated)
                // GR1/GR2 — the alphabet the medium's data is represented in, from the successful OPEN onwards.
                file.CodeSetCorrespondence = set.MediumCorrespondence;
            else if (set.Medium is CodeSetMedium.National)
                file.CodeSetNationalMedium = set.NationalMedium;
        }
        // SR3 a/b — the selected class's usage over every elementary record item; signed numeric SIGN SEPARATE.
        // ⛔ DEFERRED, not written here: both sentences ask what an item IS DESCRIBED WITH, and
        // a group-level SIGN (§2023:13.18.52.4 GR1) / USAGE (§2023:13.18.60.4 GR1) clause reaches the leaf only in a later
        // pass, so a screen run from this FD walk refused the legal `05 G SIGN IS LEADING SEPARATE. 10 N PIC
        // S9(4).`. The CLASS the clause selected is all that travels; the screen is the declared pass
        // CheckCodeSetRecordItemsPass, at PassPhase.SignResolved.
        if (alnumName is not null || natName is not null)
            file.CodeSetRecordClass = natName is not null;
        // §1985:VII.3.4.4 GR3: an external connector's CODE-SET clauses "must have the same character set": the SET each name denotes (a name is the program's
        // own and two programs may name one set differently), not the name.
        if (alnumSet is not null || natSet is not null)
        {
            string sets = $"{alnumSet?.Phrase}/{natSet?.Phrase}";
            file.FdClauses[FdClause.CodeSet] = new(sets, sets, Edition.Cursor);
        }
    }

    /// <summary>§2023:13.16.3 SR7's SECOND half — "…or for record descriptions associated with a file description entry
    /// that contains the EXTERNAL or GLOBAL clause" — the one row whose subject is the FD rather than the entry.
    /// Called once per FD after its clause loop, when <see cref="FileModel.IsExternal"/> / <c>IsGlobal</c> are
    /// known and before an implied record is materialized (that record is the compiler's, not written).</summary>
    private void ScreenFileRecordEntryNames(FileModel file)
    {
        if (!file.IsExternal && !file.IsGlobal) return;
        var rule = ClausePlacementRules.Rules.First(r => r.Kind is ClausePlacementKind.DataNameRequired);
        string clause = file.IsExternal ? (file.IsGlobal ? "EXTERNAL and GLOBAL" : "EXTERNAL") : "GLOBAL";
        foreach (var record in file.Records)
        {
            if (record.CobolName is not null) continue;
            using var _ = Edition.At(record);
            Edition.Error(rule.Code, $"a record description entry of file '{file.DisplayName}' has no data-name, and "
                + $"the file description entry contains the {clause} clause. \"{rule.SentenceIn(Edition.Edition)}\" ({EditionInfo.Designated(rule.RuleIn(Edition.Edition))})");
        }
    }
}
