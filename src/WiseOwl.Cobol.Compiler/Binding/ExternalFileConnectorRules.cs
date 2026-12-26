// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// ⛔ THE RUN UNIT'S RULES FOR AN EXTERNAL FILE CONNECTOR'S FILE CONTROL ENTRIES, ASKED OF THE COMPILATION GROUP. Every edition says that the entries of the run unit that describe one external file connector agree, and that
/// the data items some of their clauses name are external data items:
/// <list type="bullet">
/// <item><b>Agreement</b> (COBOL6847, every edition): §1985:VII.2.3.4 GR1, §1985:VIII.2.3.4 GR1 and §1985:IX.2.3.4 GR1 ("all
/// file control entries in the run unit which reference this file connector must have" the same OPTIONAL phrase, ASSIGN,
/// RECORD DELIMITER and RESERVE, and for a relative or indexed file the same organization and access mode),
/// §1985:VII.2.4.3 GR3 (a sequential file's access mode), §1985:VII.2.7.4 GR6 (PADDING CHARACTER), §1985:IX.2.5.4 GR5 (the
/// alternate keys); §2002:12.3.4.3 GR1 a) to k); §2023:12.4.5.3 GR1 a) to m). What is compared is
/// <see cref="FileEntryIdentity.Segments"/>, the identity the run time compares between separately compiled runtime
/// elements (EC-EXTERNAL-FILE-MISMATCH), so the two checks read one definition of "the same specification".</item>
/// <item><b>The RELATIVE KEY item</b> (COBOL1624, COBOL1575, every edition): §1985:VIII.2.4.4 GR8 "data-name-1 must
/// reference an external data item and the RELATIVE KEY phrase in each associated file control entry must reference
/// that same external data item in each case"; §2002:12.3.4.3 GR1i; §2023:12.4.5.3 GR1h.</item>
/// <item><b>The PADDING CHARACTER item</b> (COBOL1624, COBOL-85 and COBOL-2002, where the clause exists): §1985:VII.2.7.4
/// GR6 "If data-name-1 is specified, it must reference an external data item"; §2002:12.3.4.3 GR1h.</item>
/// <item><b>The LINAGE items</b> (COBOL1624, COBOL-85, COBOL-2002 and COBOL-2014): §1985:VII.3.7.4 GR11c "The same corresponding external data items referenced
/// by data-name-1, data-name-2, data-name-3, and data-name-4", §2002:13.3.4.3 GR2c.2 and §2014:13.4.4.3 GR2c.2 "the same corresponding external data
/// items", an error as the PADDING screen's.</item>
/// <item><b>The file description entries</b> (COBOL6847, every edition): the clauses' own rules at COBOL-85, the entry's from COBOL-2002
/// (<see cref="FileDescriptionIdentity"/>).</item>
/// <item><b>The FILE STATUS and LINAGE items</b> (COBOL1624, COBOL1573, COBOL-2023): §2023:14.8.4.2 and §2023:12.4.5.3 GR1
/// i), which Annex E.2 items 9 and 12 name as new in 2023; for LINAGE that is not so: the earlier texts state it (the item above).
/// Its severity follows the removal policy (an error
/// under strict, a warning under --permissive), the contract the continuity witnesses need: an 85 NIST program that
/// violates the new rule (IC227A, two differently-named non-external FILE STATUS items) still compiles under permissive.</item>
/// </list>
/// <para>⛔ WHERE TWO DESCRIBERS DISAGREE AND THE RUN TIME CAN RAISE THE CONDITION, THE RUN TIME ANSWERS. From COBOL-2023 a disagreement of two
/// runtime elements is a fatal exception condition: which one, the one table of the run time says
/// (<see cref="ExternalFileDescriptor.ConditionsOf"/>). "If checking is not enabled for a fatal exception condition and
/// the exception condition is detected by the compiler, the implementor is not required to produce executable code"
/// (§2023:14.6.13.1.3), and a check is made only when it "is enabled in both the activating and activated runtime elements" (§2023:14.8.4.1). So a disagreement is
/// refused here unless an activation of one of the two can raise one of its conditions (<see cref="ExternalActivationChecks.CanRaise"/>); then it is the activation's
/// (<c>ExternalTable</c>). A rule that has no condition (the file description entry's, the LINAGE items excepted) and an item that is not external are refused always.</para>
/// The compile-time reach is the group's source elements, its programs and its classes' OBJECT and FACTORY files (<see cref="Connectors"/>);
/// cross-compilation sameness is the run time's
/// (<c>ExternalTable</c>, EC-EXTERNAL-DATA-MISMATCH and EC-EXTERNAL-FILE-MISMATCH).
/// <para>⛔ EVERY REPORT HERE IS POSITIONED: this is a group-level pass, so no walker has set the
/// diagnostic cursor, and each report is made at the clause or entry it is about.</para>
/// </summary>
internal static class ExternalFileConnectorRules
{
    /// <summary>⛔ A FACT OF THE ONE CONNECTOR, KNOWN TO EVERY DESCRIBER. An EXTERNAL file connector is ONE per
    /// run unit (§2023:9.1.3), so whether the program writes it with the ADVANCING phrase is a property of the
    /// connector, not of the describer: when any unit of the group does, every describer registers it a print file
    /// (<see cref="FileModel.WrittenWithAdvancing"/>), so a plain WRITE that runs before the unit that names the phrase is
    /// first activated is still the §1985:VII.4.7.4 GR16 automatic advance (AFTER ADVANCING 1 LINE). A describer compiled
    /// apart from the group is reached by the run time's own merge at its registration (<c>FileRegistry.Register</c>).</summary>
    public static void ShareAdvancing(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes)
    {
        foreach (var group in Connectors(units, classes))
        {
            if (!group.Any(f => f.WrittenWithAdvancing)) continue;
            foreach (var f in group) f.WrittenWithAdvancing = true;
        }
    }

    /// <summary>⛔ THE ONE ENUMERATION OF THE GROUP'S EXTERNAL FILE CONNECTORS, each with the file control entries that describe it, in
    /// source order. The describers are the programs' files AND the classes' OBJECT and FACTORY files: an external file
    /// connector "may be referenced from any runtime element that describes that file connector" (§2023:9.1.5 GR1), and §2023:12.4.5.3 GR1 binds "all file control entries in the run unit that reference
    /// this file connector", whichever source element holds them. <see cref="Check"/> reads the classes' files too: reading the programs' files alone would let a class
    /// OBJECT that described a program's external file with another organization compile clean while two programs were refused.</summary>
    private static IEnumerable<IGrouping<string, FileModel>> Connectors(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes) =>
        units.SelectMany(u => u.Data.Files.Declared)
            .Concat(classes.SelectMany(c => c.Data.Files.Declared.Concat(c.FactoryData.Files.Declared)))
            .Where(f => f is { IsExternal: true, ExternalName: not null })
            .GroupBy(f => f.ExternalName!, CobolNames.Comparer);

    public static void Check(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, EditionContext edition)
    {
        var checks = new ExternalActivationChecks(units, classes, edition.Edition);
        var byExternalName = Connectors(units, classes);
        bool itemsShallBeExternal = edition.Edition.ExternalFileItemsShallBeExternal;
        var newIn2023 = EditionSeverityPolicy.For(ConstructAvailability.Removed, edition.Edition);
        foreach (var group in byExternalName)
        {
            string externalName = group.Key.ToUpperInvariant();   // the name as the diagnostics show it; equality was the fold's above
            // A describer whose kind of file was refused where it is described agrees or disagrees with nothing: the rules would compare
            // clauses its entry may not keep (a refused REPORT clause as an absent one).
            var conns = group.Where(f => !f.KindUndecided).ToList();
            if (conns.Count == 0) continue;
            // ⛔ AN OPERAND REFUSED WHERE ITS CLAUSE IS WRITTEN IS NOT JUDGED AGAIN HERE: a FILE STATUS, RELATIVE KEY
            // or LINAGE operand that names no item was reported by its resolution, and "shall be an external data item" about it
            // would be a second verdict about the same operand; the agreement rules below compare the describers whose operand
            // was NOT refused, for the same reason, and only those: the others' agreement is a fault of their own.
            foreach (var f in conns)
            {
                if (itemsShallBeExternal && f.FileStatusOperand is not null && f.FileStatusItem is { } status
                    && status.ExternalItemIdentity(f.FileStatusOccurrence) is null)
                    NotExternal(edition, externalName, f.ClauseOrEntryAt(f.FileStatusAt), "FILE STATUS", f.FileStatusOperand.Value.Name,
                        newIn2023, "ISO §2023:14.8.4.2; Annex E.2 item 9");
                if (f.Organization == FileOrganization.Relative && f.RelativeKeyOperand is not null && !f.RelativeKeyRefused
                    && f.RelativeKeyItem?.ExternalItemIdentity(f.RelativeKeyOccurrence) is null)
                    NotExternal(edition, externalName, f.ClauseOrEntryAt(f.RelativeKeyAt), "RELATIVE KEY", f.RelativeKeyOperand.Value.Name,
                        DiagnosticSeverity.Error, edition.Edition.CiteRule("§1985:VIII.2.4.4 GR8", "§2023:12.4.5.3 GR1h", y2002: "§2002:12.3.4.3 GR1i",
                            y2014: "§2014:12.4.4.3 GR1h"));
                if (f.Padding is { DataName: { } pad, Item: not null } p && p.Item.ExternalItemIdentity(p.Occurrence) is null)
                    NotExternal(edition, externalName, p.At, "PADDING CHARACTER", pad.Name,
                        DiagnosticSeverity.Error, edition.Edition.CiteRuleRemoved2014("§1985:VII.2.7.4 GR6", "§2002:12.3.4.3 GR1h", "§2014:E.2 item 19"));
                // Every text has the rule (§1985:VII.3.7.4 GR11c, §2002:13.3.4.3 GR2c.2, §2014:13.4.4.3 GR2c.2), an error as the PADDING screen
                // above is; 2023 states it of the run unit's elements too (§2023:14.8.4.2).
                if (f.Linage is { } lin)
                    foreach (var op in lin.Operands)
                        if (op.DataName is { } opName && op.Item is { } linageItem && linageItem.ExternalItemIdentity(op.Occurrence) is null)   // literal operands are exempt
                            NotExternal(edition, externalName, f.ClauseOrDescriptionAt(op.At), "LINAGE", opName.Name,
                                itemsShallBeExternal ? newIn2023 : DiagnosticSeverity.Error,
                                edition.Edition.CiteRule("§1985:VII.3.7.4 GR11c", "§2023:14.8.4.2; Annex E.2 item 9",
                                    y2002: "§2002:13.3.4.3 GR2c.2", y2014: "§2014:13.4.4.3 GR2c.2"));
            }
            // The agreement rules relate two describers; one has nothing to agree with (a lone program's external file
            // is checked against the other runtime elements at run time), except the rules an entry owes itself: its own
            // record descriptions are one length (§1985:VII.3.8.4 GR2).
            if (conns.Count < 2)
            {
                if (edition.Edition.ExternalFileRecordsAreOneLength) CheckFileDescriptions(edition, checks, externalName, conns);
                continue;
            }

            // FILE STATUS (VCR 18, new in 2023): if ANY corresponding SELECT specifies FILE STATUS, ALL shall, each naming
            // the same corresponding external data item (§2023:12.4.5.3 GR1i).
            if (itemsShallBeExternal && conns.Any(f => f.FileStatusOperand is not null))
                SameItem(edition, checks, ExternalFileItem.FileStatus, [.. conns.Where(f => !f.FileStatusRefused)], FileEntryIdentity.FileStatusRef, f => f.ClauseOrEntryAt(f.FileStatusAt),
                    DiagnosticCatalog.ExternalFileStatusConsistency, newIn2023,
                    $"external file '{externalName}': all corresponding SELECT statements in the run unit shall "
                    + "specify FILE STATUS naming the same corresponding external data item, the same storage: the same "
                    + "character positions of the same external record, whatever the item is named "
                    + "(ISO §2023:12.4.5.3 GR1(i); Annex E.2 item 12)",
                    "ISO §2023:12.4.5.3 GR1(i) / §2023:14.8.4.2 / Annex E.2 item 12", externalName);

            // RELATIVE KEY: for an external RELATIVE file, every corresponding SELECT names the same external data item, which is
            // the same storage (§2023:14.8.4.2 "shall refer to the same corresponding storage"): ExternalItemIdentity carries the
            // item's character positions in the external record, and never a name below the record: not the
            // groups between, not the item's own.
            if (conns.Any(f => f.Organization == FileOrganization.Relative) && conns.Any(f => f.RelativeKeyOperand is not null))
                SameItem(edition, checks, ExternalFileItem.RelativeKey, [.. conns.Where(f => !f.RelativeKeyRefused)], FileEntryIdentity.RelativeKeyRef, f => f.ClauseOrEntryAt(f.RelativeKeyAt),
                    DiagnosticCatalog.ExternalRelativeKeyConsistency, DiagnosticSeverity.Error,
                    $"external relative file '{externalName}': all corresponding SELECT statements in the run unit "
                    + "shall specify RELATIVE KEY naming the same external data item, the same storage: the same character "
                    + "positions of the same external record, whatever the item is named ("
                    + edition.Edition.CiteRule("§1985:VIII.2.4.4 GR8", "§2023:12.4.5.3 GR1h", y2002: "§2002:12.3.4.3 GR1i",
                        y2014: "§2014:12.4.4.3 GR1h") + ")",
                    edition.Edition.Cite("§1985:VIII.2.4.4 GR8", "§2023:12.4.5.3 GR1h", y2002: "§2002:12.3.4.3 GR1i",
                        y2014: "§2014:12.4.4.3 GR1h"), externalName);

            // Every other specification: the entry identity's segments, each entry against EVERY earlier describer, by each
            // segment's own agreement (FileEntrySegment.Agrees). Pairwise, because the RECORD DELIMITER item's agreement is not
            // transitive (an omitted clause agrees with STANDARD-1 and with BINARY-SEQUENTIAL, which disagree),
            // so agreeing with the first describer proves nothing about the second; the run time compares pairwise too.
            var seen = new List<(FileModel File, IReadOnlyList<FileEntrySegment> Entry)>();
            foreach (var f in conns)
            {
                var mine = FileEntryIdentity.Segments(f);
                var differing = seen.Where(earlier => !checks.CanRaise(ExternalFileDescriptor.ConditionsOf(ExternalFileItem.Entry, itemsCompared: false), earlier.File, f))
                    .SelectMany(earlier => Enumerable.Range(0, mine.Count).Where(i => !mine[i].Agrees(earlier.Entry[i])))
                    .Select(i => (int?)i).FirstOrDefault();
                seen.Add((f, mine));
                if (differing is not { } d) continue;   // one report per entry: the first clause that differs
                using (edition.At(f.EntryAt))
                    edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                        $"external file '{externalName}': this file control entry and an earlier one in the run unit "
                        + $"that describes the file connector differ in {mine[d].Clause} — every entry of an external "
                        + "file connector specifies it the same way ("
                        + edition.Edition.CiteRule("§1985:VII.2.3.4 GR1, §1985:VII.2.7.4 GR6, §1985:VII.2.8.4 GR6, §1985:VIII.2.3.4 GR1, §1985:IX.2.3.4 GR1",
                            "§2023:12.4.5.3 GR1", y2002: "§2002:12.3.4.3 GR1",
                            y2014: "§2014:12.4.4.3 GR1") + ")");
            }
            CheckFileDescriptions(edition, checks, externalName, conns);
            if (edition.Edition.ExternalFileRecordsAreOneLength) continue;
            CheckRecordSizes(edition, externalName, conns);
            CheckFormat(edition, externalName, conns);
        }
    }

    /// <summary>The FORMAT clause's rule for an external file connector (ISO §2023:13.18.24.4 GR12; ISO/IEC 1989:2002 §13.16.22.3 GR12): "If the
    /// associated file connector is an external file connector, all file description entries in the run unit that are associated with that file
    /// connector shall specify the same FORMAT clause." An entry that writes none disagrees with one that writes it; the clauses agree when
    /// they select the same kinds of data item (BIT, CHARACTER and NUMERIC in any order, §2023:5.2.6.4). Reported at the first entry that
    /// differs from the first describer's, as the entry identity's segments are (COBOL6847).</summary>
    private static void CheckFormat(EditionContext edition, string externalName, List<FileModel> conns)
    {
        var first = conns[0];
        foreach (var f in conns.Skip(1))
        {
            if (f.Format == first.Format) continue;
            using (edition.At(f.ClauseOrDescriptionAt(f.Format is null ? default : f.FormatAt)))
                edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                    $"external file '{externalName}': this file description entry and the first one in the run unit that describes the file connector "
                    + $"differ in their FORMAT clause ({Describe(f.Format)} against {Describe(first.Format)}) — the entries of an external file connector "
                    + $"specify the same FORMAT clause ({RecordFormatCitations.FormatGeneral(edition.DialectLevel, "GR12")})");
            return;   // one report per connector: the first entry that differs
        }

        static string Describe(WiseOwl.Cobol.Runtime.IO.RecordFormatKinds? kinds) =>
            kinds is null ? "none" : "FORMAT " + string.Join(" ", kinds.Value.ToString().Split(", ").Select(k => k.ToUpperInvariant()));
    }

    /// <summary>The later editions' rule of the sizes (§2002:13.3.4.3 GR2d, §2014:13.4.4.3 GR2d, §2023:13.4.5.4 GR2d): "All file description entries shall have
    /// the same smallest and largest record size", whether an entry's RECORD clause states them or its record descriptions do (§2023:13.18.43.4 GR5, GR9, GR10).
    /// Reported at the first entry that differs from the first describer's. Two entries whose records of one name differ in size break the external
    /// record's own rule, which reports it (<see cref="ExternalRecordDescriptionRules"/> below COBOL-2023, EC-EXTERNAL-FORMAT-CONFLICT from it).</summary>
    private static void CheckRecordSizes(EditionContext edition, string externalName, List<FileModel> conns)
    {
        var sized = conns.Select(f => (File: f, Sizes: FileDescriptionIdentity.RecordSizes(f))).Where(p => p.Sizes is not null).ToList();
        foreach (var (f, sizes) in sized.Skip(1))
        {
            var first = sized[0];
            if (sizes == first.Sizes || DisagreeInARecord(first.File, f)) continue;
            using (edition.At(f.ClauseOrDescriptionAt(f.RecordClause?.At ?? default)))
                edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                    $"external file '{externalName}': the records of this file description entry are {Shown(sizes!.Value)} and those of the first one in the run "
                    + $"unit that describes the file connector are {Shown(first.Sizes!.Value)} — the entries of an external file connector have the same smallest and "
                    + $"largest record size ({edition.Edition.CiteRule("", "§2023:13.4.5.4 GR2d", y2002: "§2002:13.3.4.3 GR2d", y2014: "§2014:13.4.4.3 GR2d")})");
            return;   // one report per connector: the first entry that differs
        }

        static string Shown((int Min, int Max) s) => s.Min == s.Max ? $"{s.Max} bytes" : $"{s.Min} to {s.Max} bytes";
        static bool DisagreeInARecord(FileModel a, FileModel b) =>
            (from x in a.WrittenRecords
             from y in b.WrittenRecords
             where x.CobolName is not null && y.CobolName is not null && CobolNames.Comparer.Equals(x.CobolName, y.CobolName)
             select RecordLayout.MaxRecordSize(x) != RecordLayout.MaxRecordSize(y)).Any(differs => differs);
    }

    /// <summary>The agreement rules of the file DESCRIPTION entries (<see cref="FileDescriptionIdentity"/>: X3.23-1985's, one per clause, or the later
    /// editions' own rule of the entry), asked in the same pass
    /// as the file control entries' and reported the same way (COBOL6847), at the clause the entry writes. Each rule compares the clauses the entries WRITE:
    /// an entry is compared with every earlier entry of the run unit that writes the clause. A rule whose entries must all write the clause once one does
    /// (<see cref="FileDescriptionIdentity.Rule.AbsentCite"/>: LINAGE, REPORT) also reports, at its file description entry, every entry that writes none
    /// while another writes one, wherever the two stand in the group.</summary>
    private static void CheckFileDescriptions(EditionContext edition, ExternalActivationChecks checks, string externalName, List<FileModel> conns)
    {
        foreach (var rule in edition.Edition.ExternalFileRecordsAreOneLength ? FileDescriptionIdentity.Rules : FileDescriptionIdentity.LaterRules(edition.Edition))
        {
            var writers = new List<(FileModel File, FdClauseValue Value)>();
            var writer = rule.AbsentCite is null ? null : conns.Select(f => FileDescriptionIdentity.Of(f, rule)).FirstOrDefault(v => v is not null);
            foreach (var f in conns)
            {
                if (FileDescriptionIdentity.Of(f, rule) is not { } mine)
                {
                    if (writer is { } w)
                        using (edition.At(f.DescriptionAt))
                            edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                                $"external file '{externalName}': this file description entry does not write {rule.Clause}, and another entry in the run unit "
                                + $"that describes the file connector writes it (\"{w.Written}\") — every entry of an external file connector writes it if any does "
                                + $"({EditionInfo.Designated(rule.AbsentCite!)})");
                    continue;
                }
                var earlier = writers.ToList();
                writers.Add((f, mine));
                if (earlier.Count == 0)
                {
                    if (rule.Agree(mine.Value, mine.Value)) continue;
                    using (edition.At(f.ClauseOrDescriptionAt(mine.At)))
                        edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                            $"external file '{externalName}': this file description entry specifies {rule.Clause} and its own record descriptions are not all the same length "
                            + $"(\"{mine.Written}\") — the entries of an external file connector agree in it ({EditionInfo.Designated(rule.Cite)})");
                    continue;
                }
                if (earlier.Where(e => !rule.Agree(e.Value.Value, mine.Value) && !IsRunTimeLinage(e.File, e.Value)).Select(e => (FdClauseValue?)e.Value).FirstOrDefault() is not { } first) continue;
                using (edition.At(f.ClauseOrDescriptionAt(mine.At)))
                    edition.Error(DiagnosticCatalog.ExternalFileEntryDisagreement,
                        $"external file '{externalName}': this file description entry and an earlier one in the run unit that writes {rule.Clause} "
                        + $"differ in what they specify (\"{mine.Written}\" against \"{first.Written}\") — the entries of an external file connector agree "
                        + $"in it ({EditionInfo.Designated(rule.Cite)})");

                // The two LINAGE clauses differ in their data items alone, which the activation answers for (§2023:14.8.4.2).
                bool IsRunTimeLinage(FileModel other, FdClauseValue theirs) =>
                    rule.Key == FdClause.Linage && FileDescriptionIdentity.LiteralOperandsAgree(theirs.Value, mine.Value)
                    && checks.CanRaise(ExternalFileDescriptor.ConditionsOf(ExternalFileItem.Linage, itemsCompared: true), other, f);
            }
        }
    }

    private static void NotExternal(EditionContext edition, string ext, Editions.DiagnosticCursor at, string clause, string name,
        DiagnosticSeverity severity, string cite)
    {
        using (edition.At(at))
            edition.Report(new EditionDiagnostic(DiagnosticCatalog.ExternalFileItemNotExternal.Code, severity,
                DiagnosticCatalog.ExternalFileItemNotExternal.Id,
                $"external file '{ext}': the {clause} data item '{name}' shall be an external data item ({cite})",
                $"external file '{ext}'", cite));
    }

    /// <summary>"If any specifies it, all shall, naming the same item", of the pairs of describers whose difference no activation can raise: report the first of their
    /// describers that names no external item, else the later one of the first pair.</summary>
    private static void SameItem(EditionContext edition, ExternalActivationChecks checks, ExternalFileItem item, List<FileModel> conns, Func<FileModel, string?> reference,
        Func<FileModel, Editions.DiagnosticCursor> at, DiagnosticDescriptor code, DiagnosticSeverity severity, string message,
        string cite, string externalName)
    {
        var refs = conns.Select(reference).ToList();
        var pairs = (from i in Enumerable.Range(0, refs.Count)
                     from j in Enumerable.Range(i + 1, refs.Count - i - 1)
                     let violated = ExternalFileDescriptor.ConditionsOfReferences(item, refs[i], refs[j])
                     where violated != ExternalChecks.None && !checks.CanRaise(violated, conns[i], conns[j])
                     select (Earlier: i, Later: j)).ToList();
        if (pairs.Count == 0) return;
        int odd = pairs.SelectMany(p => new[] { p.Earlier, p.Later }).Where(i => refs[i] is null or ExternalFileDescriptor.NotExternal).DefaultIfEmpty(pairs[0].Later).Min();
        using (edition.At(at(conns[odd])))
            edition.Report(new EditionDiagnostic(code.Code, severity, code.Id, message, $"external file '{externalName}'", cite));
    }
}
