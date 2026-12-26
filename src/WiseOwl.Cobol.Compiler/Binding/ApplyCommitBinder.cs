// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The APPLY COMMIT clause of the I-O-CONTROL paragraph (ISO §2023:12.4.6.3): the clause's files and identifiers, its syntax rules
/// (§2023:12.4.6.3.3 SR1-SR11), and the one report of the rules other clauses and statements state about a file subject to it.
/// <see cref="IoControlBinder"/> hands it the clause as it walks the paragraph; <see cref="Passes.ResolveFilesPass"/> resolves its
/// identifiers. The data binder constructs one per unit (<see cref="DataBinder.ApplyCommit"/>).
/// </summary>
internal sealed class ApplyCommitBinder(DataBinder host, EditionContext edition)
{
    private readonly DataBinder _host = host;

    private EditionContext Edition { get; } = edition;

    /// <summary>The source element's APPLY COMMIT clause (ISO §2023:12.4.6.3), or null when its I-O-CONTROL
    /// paragraph writes none. The code generator registers it at the runtime element's activation (§2023:12.4.6.3.4 GR5).</summary>
    internal ApplyCommitModel? Clause { get; private set; }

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
    internal void BindApplyCommitClause(Core.ApplyCommitClauseContext apply, Core.NestedProgramContext[] containedPrograms)
    {
        _containedPrograms = containedPrograms;
        if (Clause is not null)
        {
            // The clauses SR8's "the same or another APPLY COMMIT clause" and §2023:9.1.18.1's "one or more APPLY COMMIT clauses" tell apart are those of the run
            // unit's elements (§2023:9.1.18.2: "Multiple runtime elements of a run unit may have APPLY COMMIT clauses in effect"), one in each.
            Edition.Error(DiagnosticCatalog.ApplyCommitClauseRule, "APPLY COMMIT: a second APPLY COMMIT clause is written in the I-O-CONTROL paragraph, whose "
                + "general format has one: name every file and data item in it — ISO §2023:12.4.6.2: \"[ [ apply-commit-clause] . ]\", with no ellipsis");
            return;
        }
        var clause = Clause = new ApplyCommitModel { At = Edition.Cursor };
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
            clause.Identifiers.Add((_host.DataNameOperands.ClauseDataName(operand, "APPLY COMMIT identifier-1", _host.DataNameOperands.OperandSubscriptRule("", "", "", "")), Edition.Cursor));
        }
    }

    /// <summary>Post-build (the data division is bound and indexed), resolve the APPLY COMMIT clause's identifier-1
    /// operands and collect what §2023:12.4.6.3.3 SR9 makes subject to it, asking the syntax rules that need a resolved
    /// item: SR3 (an unreferenced-modified, distinct, non-overlapping 01 or 77 item of the LINKAGE, WORKING-STORAGE or
    /// LOCAL-STORAGE SECTION; the reference-modified shape is already refused by <see cref="DataNameOperands.ClauseDataName"/>), SR7 (no
    /// object reference), SR8 (both or neither of two 01/77 items one of which depends on the other), SR9 (the
    /// implicit items' sections) and SR10 (no BASED item). Called after <see cref="FileResolver.ResolveFiles"/>, whose FILE
    /// STATUS, LINAGE and RECORD DEPENDING resolutions SR9 reads.</summary>
    internal void ResolveApplyCommit()
    {
        if (Clause is not { } clause) return;
        var listed = new Dictionary<DataItem, Editions.DiagnosticCursor>(ReferenceEqualityComparer.Instance);
        foreach (var (operand, at) in clause.Identifiers)
        {
            if (ScreenEnclosingFileOperand(operand, at)) continue;
            if (_host.DataNameOperands.ResolveClauseOperand(operand, "APPLY COMMIT identifier-1", at, out bool _) is not { } item) continue;
            using var _ = Edition.At(at);
            if (item.Level is not (1 or 77) || item.Section is not (EntrySection.WorkingStorage
                    or EntrySection.LocalStorage or EntrySection.Linkage))
            {
                ApplyCommitRule($"'{item.DisplayName}' is not a 01 or 77 level item of the linkage, working-storage or "
                    + "local-storage section", "SR3", "Multiple instances of Identifier-1 shall represent different "
                    + "non-overlapping 01 or 77 level data-items in the linkage, working-storage and local-storage sections.");
                continue;
            }
            if (!listed.TryAdd(item, at) || clause.Items.Any(other => SharesStorage(item, other.Item)))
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
            foreach (var table in RecordTree.DescendantsOf(root).Prepend(root))
                if (table.OccursSpec?.Depending is { } obj && !ReferenceEquals(obj.Root, root)
                    && obj.Root.Section is EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.Linkage
                    && listed.ContainsKey(root) != listed.ContainsKey(obj.Root)
                    && !IsSubjectElsewhere(listed.ContainsKey(root) ? obj : root))
                {
                    using var _ = Edition.At(listed.TryGetValue(root, out var named) ? named : listed[obj.Root]);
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
    /// (<see cref="DataNameOperands.ResolveClauseOperand"/>).</summary>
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
        if (RecordTree.DescendantsOf(item).Prepend(item).FirstOrDefault(i => i.Pic?.Usage == Usage.ObjectReference) is { } objRef)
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
}
