// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using WiseOwl.Cobol.Runtime;
using Core = CobolParserCore;

/// <summary>Where every data description entry of a section stands, declared before any of it binds, and the
/// level and record-boundary facts of an entry; the order in which the records then bind is <see cref="DescriptionDemand"/>'s.
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>Record where every data description entry under <paramref name="scope"/> stands, BEFORE any of it binds:
    /// the section runs exactly as <see cref="FileSectionBinder.BindFileSection"/>, the WORKING-STORAGE / LOCAL-STORAGE walks and
    /// <see cref="LinkageBinder.CallBindLinkage"/> hand them to <see cref="BindEntries"/>. (An FD or SD with no file-name binds no
    /// records, so it contributes none.)</summary>
    internal void DeclareDataEntryRuns(Core.DataDivisionContext scope)
    {
        if (scope.fileSection() is { } fs)
        {
            foreach (var fd in fs.fileDescriptionEntry())
                if (fd.fileName() is not null) DeclareRun(fd.dataDescriptionEntry(), EntrySection.File);
            foreach (var sd in fs.sortMergeDescriptionEntry())
                if (sd.fileName() is not null) DeclareRun(sd.dataDescriptionEntry(), EntrySection.File);
        }
        if (scope.workingStorageSection() is { } ws) DeclareRun(ws.dataDescriptionEntry(), EntrySection.WorkingStorage);
        if (scope.localStorageSection() is { } ls) DeclareRun(ls.dataDescriptionEntry(), EntrySection.LocalStorage);
        if (scope.linkageSection() is { } lk)
            DeclareRun(lk.dataDescriptionEntry(), EntrySection.Linkage);
        if (scope.communicationSection() is { } cs)
            foreach (var cd in cs.communicationDescriptionEntry())
                DeclareRun(cd.dataDescriptionEntry(), EntrySection.Communication);
    }

    private void DeclareRun(Core.DataDescriptionEntryContext[] run, EntrySection section)
    {
        for (int i = 0; i < run.Length; i++)
        {
            var e = run[i];
            if (e.dataDescriptionBody()?.constantEntryBody() is not null || EntryLevel(e) == 88) continue;
            // data-name-3 is "implicitly defined" by the entry of its table (§2023:13.18.38.3 SR30), FILLER or not.
            if (CapacityRegisterWord(e) is { } register) Symbols.DataNames.DeclareDataEntry(register.GetText(), new DataEntryPlace(run, i, section));
            if (e.dataName()?.GetText() is not { } name || CobolNames.Same(name, "FILLER")) continue;
            Symbols.DataNames.DeclareDataEntry(name, new DataEntryPlace(run, i, section));
        }
    }

    /// <summary>The data-name-3 the CAPACITY IN phrase of <paramref name="entry"/>'s OCCURS clause defines, as written, or null when the entry
    /// has no such phrase or writes no bare data-name there (<see cref="CapacityRegisterName"/> reports that).</summary>
    internal static Core.CobolWordContext? CapacityRegisterWord(Core.DataDescriptionEntryContext entry)
    {
        foreach (var clause in entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause() ?? [])
            foreach (var phrase in clause.occursClause()?.occursDynamicPhrase() ?? [])
                if (phrase.CAPACITY() is not null && phrase.dataReference() is { } defined && defined.dataReferenceSuffix().Length == 0)
                    return defined.cobolWord();
        return null;
    }

    /// <summary>The entry's level-number, or -1 when it is unreadable (LevelNumberPass has reported it).</summary>
    internal static int EntryLevel(Core.DataDescriptionEntryContext e) =>
        e.levelNumber().Value() ?? -1;

    /// <summary>Does the entry open a record — a level-01 or level-77 data description entry (a constant entry is
    /// level 01 too, but describes no record and ends the one before it)?</summary>
    internal static bool OpensRecord(Core.DataDescriptionEntryContext e) =>
        EntryLevel(e) is 1 or 77 && e.dataDescriptionBody()?.constantEntryBody() is null;

    internal static bool EndsRecord(Core.DataDescriptionEntryContext e) =>
        EntryLevel(e) is 1 or 77;

    // ── The REPORT SECTION's entries (§2023:13.10.3 SR11) ─────────────────────────────────────────────

    /// <summary>Where one report group description entry stands: its RD's entry list, its index there and the
    /// report-name (<paramref name="ReportName"/>, the comparison spelling a qualifier is matched against, and
    /// <paramref name="ReportWritten"/>, as the RD wrote it, which a diagnostic prints). A report entry is no <see cref="DataItem"/> that <see cref="NameResolution.DataItemNamed"/> sees, so
    /// a constant's length phrase finds it through the symbol table (<see cref="ReportNames.DeclareReportEntries"/>,
    /// <see cref="WiseOwl.Cobol.Compiler.Symbols.NameClass.ReportEntry"/>), and its description is read from here
    /// (<see cref="DescribeReportItem"/>) by the report walk and the length phrase alike.</summary>
    internal sealed record ReportEntryLocation(Core.ReportGroupEntryContext[] Entries, int Index, string ReportName, string ReportWritten)
    {
        public Core.ReportGroupEntryContext Entry => Entries[Index];

        /// <summary>An ELEMENTARY report item: no entry follows it at a higher level-number (§2023:13.15 — the level
        /// hierarchy; the replay subtree of <c>BindReportEntries</c> is measured the same way).</summary>
        public bool IsElementary => Index + 1 >= Entries.Length || ReportEntryLevel(Entries[Index + 1]) <= ReportEntryLevel(Entry);

        /// <summary>The names that qualify the entry, innermost first: each named report group description entry it
        /// is subordinate to, then its report-name (§2023:8.4.2.2.3 SR4; §2023:8.4.2.2.2 Format 1's file-report-qualifier).</summary>
        public IEnumerable<string> Qualification
        {
            get
            {
                int level = ReportEntryLevel(Entry);
                for (int j = Index - 1; j >= 0 && level > 1; j--)
                {
                    int l = ReportEntryLevel(Entries[j]);
                    if (l >= level) continue;
                    level = l;
                    if (Entries[j].dataName().NameOrNull() is { } name) yield return name;
                }
                yield return ReportName;
            }
        }
    }

    internal static int ReportEntryLevel(Core.ReportGroupEntryContext e) =>
        e.levelNumber().Value() ?? -1;

    /// <summary>⛔ AN ENTRY'S TABLE BOUNDS BIND AFTER ITS ITEM EXISTS. <c>05 A3 OCCURS K3. 10 W3 PIC
    /// X(4).</c> with <c>01 K3 CONSTANT AS LENGTH OF W3 (1).</c>: A3's OCCURS bound demands K3, and K3 measures W3, an
    /// entry subordinate to A3. §2023:13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be dependent,
    /// directly or indirectly, upon the value of constant-name-1") is not violated — an element's length does not
    /// depend on the occurrence count — so W3 binds ahead of the walk (<see cref="BindLaterEntriesOfOpenRecord"/>)
    /// under A3's item, which therefore exists, linked into its record and known as a table
    /// (<see cref="DataItem.TableBoundsPending"/>), before the bounds are evaluated. A3's description stays open
    /// meanwhile (<see cref="IsDescriptionOpen"/>): a constant that measures A3 or an ancestor is the SR4 cycle.
    /// <para>Each bound is an integer literal or an integer constant-name (§2023:13.10.3 SR2), read by
    /// <see cref="IntegerOperandConstants.IntegerOperandValue"/>. The table is allocated at its MAXIMUM occurrence count — the last fixed
    /// bound (integer-2 of a Format 2 table, the sole bound of a fixed one) — per §2023:8.5.1.8; the minimum, DEPENDING,
    /// KEY and dynamic-capacity surface is the <see cref="OccursSpec"/>.</para></summary>
    private void BindTableBounds(DataItem item, DescriptionDemand.OpenDescription description)
    {
        if (!Demand.TakePendingTableBounds(item, out var occ)) return;
        description.Item = item;
        string where = $"data item '{item.DisplayName}'";
        int? occurs = occ.integerOperand() is { Length: > 0 } bounds && IntegerOperands.IntegerOperandValue(bounds[^1], where) is { } n
            ? n : null;
        var spec = OdoBindOccursSpec(occ, where, occurs);
        // A table whose placement is refused, or whose number of occurrences is none, is no table, and a reference to it is judged by neither count.
        if (occurs is null && occ.integerOperand() is { Length: > 0 } && spec is not { IsDynamic: true } || item.OccursRefused) item.RefuseTable();
        else item.BindTableBounds(occurs, spec);
    }

    /// <summary>A CLAUSE copy (TYPE, SAME AS) of <paramref name="from"/>'s entry: <see cref="DescriptionCopier.Copy"/>, with
    /// the PICTURE profile as WRITTEN when a constant's length phrase completed <paramref name="from"/> ahead. The
    /// pipeline expands every clause before the §2023:13.18.60.4 GR1 / §2023:13.18.52.4 GR1 walks, so a copy reads the entry as
    /// it stood before its ancestors' USAGE and SIGN reached it: `01 S SAME AS E.` with E under GROUP-USAGE NATIONAL
    /// stays PIC 9(3) DISPLAY (§2023:13.18.49.4 GR3 transfers a usage only from a group S itself is subordinate to),
    /// whether or not `CONSTANT AS BYTE-LENGTH OF E` measured E first.</summary>
    internal void CopyClauseDescription(DataItem from, DataItem to, DescriptionReceiver receiver)
    {
        DescriptionCopier.Copy(from, to, receiver, Demand.WrittenAhead(from));
    }
}
