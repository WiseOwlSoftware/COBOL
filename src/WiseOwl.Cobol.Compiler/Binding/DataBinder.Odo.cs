// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The OCCURS DEPENDING ON half of the data binder (ISO/IEC 1989:2023 §2023:13.18.38): Format-2 clause capture
/// (<see cref="OdoBindOccursSpec"/>) and the post-build resolution + structural-validation pass
/// (<see cref="OdoResolvePass.Run"/>). Partial-class extension over <c>DataBinder</c> — the entry binder stores the array
/// capacity (the MAXIMUM, §2023:8.5.1.8) in <see cref="DataItem.Occurs"/> and the bounds/DEPENDING/KEY surface here.
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>The data-name-1 a TYPE DECLARATION's own OCCURS DEPENDING <paramref name="table"/> names, read as the
    /// declaration is written: the recorded link (<see cref="OccursSpec.Depending"/>) when data-name-1 is inside the declaration,
    /// else the one item the reference identifies from the declaration's own element (§2023:8.4.2.2.1 SR5 qualifies from where
    /// the description is placed, and a declaration standing as itself is placed where it is written), when §2023:13.18.38.3
    /// admits it (<see cref="DependingAdmission"/>). <c>OdoResolvePass</c> records no link outside the declaration, because a
    /// use site resolves its own copy's; a type-name argument (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a) is the declaration
    /// itself, whose length §2023:13.18.38.4 GR8a reads from that item. Null when none is identified, several are, or the
    /// one identified is not admitted (each reported at the clause's own resolution when a placement copies it).</summary>
    /// <summary><paramref name="dref"/> when it is written with a subscript that is not an integer literal and <paramref name="row"/> admits one in
    /// the edition in force, so its positions are bound once the operand resolves (<see cref="DataNameOccurrences.ResolveClauseOccurrence"/>); null otherwise.</summary>
    internal Core.DataReferenceContext? RunTimeSubscripted(Core.DataReferenceContext dref, SubscriptedClauseOperand row) =>
        row.AdmitsAt(Edition.Edition) && row.AdmitsAnySubscriptForm && DataNameOperands.ReadOperandSuffixes(dref) is { Subscripts: > 0, Subscript.NonLiteral: true }
            ? dref : null;

    internal DataItem? DeclarationDepending(DataItem table)
    {
        if (table.OccursSpec is not { DependingOperand: { } operand } spec) return null;
        if (spec.Depending is { } recorded) return recorded;
        return Symbols.IdentifyDependingOperand(table, operand, ScopeOf(table.Root)).Single is { } dep
               && DependingAdmission.Of(table, dep, spec.DependingOccurrence).Admitted
            ? dep : null;
    }

    /// <summary>Capture an OCCURS clause's structured description: the Format-2 <c>integer-1 TO integer-2</c>
    /// bounds and DEPENDING ON name, plus the ASCENDING/DESCENDING KEY data-names (Formats 1 and 2, §2023:13.18.38
    /// GR3). Returns <see langword="null"/> for a plain keyless fixed table — <see cref="DataItem.Occurs"/>
    /// alone carries those (the dominant case stays allocation-free).</summary>
    internal OccursSpec? OdoBindOccursSpec(Core.OccursClauseContext occ, string where, int? maxBound)
    {
        NarrowToDataDivisionFormats(occ, where);
        bool depending = occ.DEPENDING() is not null;
        // ONE list in PHRASE ORDER — ISO §2023:13.18.38.4 GR3 "If more than one data-name-2 is specified, they are
        // specified in descending order of significance", which is what §2023:14.9.37.3 SR11 is a rule about. Splitting
        // the phrase into per-direction lists would lose the relative order of a mixed
        // `ASCENDING KEY IS A B DESCENDING KEY IS C`. The name AND ITS QUALIFIERS: §2023:13.18.38.3 SR3
        // confines data-name-2 to the OCCURS entry or an entry subordinate to it, but two subordinates may share the
        // name, and then `K OF B` is the only thing that says which one is the key (§2023:8.4.2.2.3 SR1). The capture
        // keeps the whole qualified reference: the base word alone would let the lookup take the first K under the table.
        var keys = new List<OccursKey>();
        foreach (var kc in occ.occursKeyClause())
        {
            bool descending = kc.DESCENDING() is not null;
            // SCREENED first: §2023:13.18.38.3 SR2 "Data-name-1 and data-name-2 shall not be
            // subscripted" and SR5 "Data-name-2 shall be specified without the subscripting normally required" —
            // a written subscript is refused here, never dropped in silence. A refused key is not recorded: the
            // refusal is the verdict, and a key named by its written spelling would only draw a second one.
            foreach (var k in kc.dataReference())
            {
                var key = DataNameOperands.ClauseDataName(k, $"{where}: OCCURS KEY IS", DataNameOperands.OperandSubscriptRule("data-name-2 \"must be specified without the subscripting normally required\" (§1985:VI.5.8.3 SR4)", "\"Data-name-2 shall be specified without the subscripting normally required\" (ISO §2002:13.16.36.2 SR5)", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:13.18.38.2 SR2)", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2023:13.18.38.3 SR2)"));
                if (!State.Clauses.RefusedClauseOperands.Contains(key.Name)) keys.Add(new OccursKey(key, descending));
            }
        }

        // Format 4 — a DYNAMIC-capacity table (§2023:13.18.38 Format 4, D9): capture CAPACITY IN / FROM / TO / INITIALIZED
        // (each at most once and in the printed order — NarrowToDataDivisionFormats has refused anything else, so a
        // phrase here is the only one of its kind). ALWAYS returns a spec (a keyless dynamic table still needs IsDynamic recorded,
        // unlike a keyless fixed table where DataItem.Occurs alone suffices). DataItem.Occurs stays null — a dynamic
        // table has no fixed physical capacity; its storage is the out-of-line CobolDynTable.
        if (occ.DYNAMIC() is not null)
        {
            // COBOL-2014 introduction gate: VersionConformancePass ParseArm.VisitOccursClause (rearch 14g.3,
            // recognition — once per source occursClause; a per-DataItem bound-arm walk would over-count TYPE clones).
            string? capName = null, capWritten = null; DiagnosticCursor capAt = default; int? fromCap = null; int? toCap = null; bool initialized = false;
            foreach (var ph in occ.occursDynamicPhrase())
            {
                if (ph.CAPACITY() is not null && ph.dataReference() is { } capRef)
                {
                    capName = CapacityRegisterName(capRef, where);
                    capWritten = capName is null ? null : CobolWordRule.WrittenSpelling(capRef, capName);
                    capAt = ExpansionToken.CursorOf(capRef.Start);
                }
                else if (ph.INITIALIZED() is not null) initialized = true;
                else if (ph.FROM() is not null && ph.integerOperand() is { } fl)
                {
                    if (IntegerOperands.IntegerOperandValue(fl, where) is { } from) fromCap = DynamicBoundWithinMaximum(ph, "FROM", fl, from);
                }
                else if (ph.TO() is not null && ph.integerOperand() is { } tl)
                {
                    if (IntegerOperands.IntegerOperandValue(tl, where) is { } to) toCap = DynamicBoundWithinMaximum(ph, "TO", tl, to);
                }
            }
            var dyn = new OccursSpec
            {
                Min = fromCap ?? 0, Max = 0, IsDynamic = true,
                CapacityName = capName, CapacityNameWritten = capWritten, CapacityNameAt = capAt, InitialCap = fromCap, ExpectedMax = toCap, Initialized = initialized,
            };
            dyn.Keys.AddRange(keys);
            return dyn;
        }
        if (!depending && keys.Count == 0) return null;

        // Each fixed bound is an integer literal or an integer constant-name (§2023:13.10.3 SR2); the caller already
        // resolved the LAST bound (the maximum) via IntegerOperandValue — <paramref name="maxBound"/> — so an
        // unresolvable bound reports exactly once. Only integer-1 of a Format-2 pair resolves here.
        var bounds = occ.integerOperand();
        // Format 2 is `OCCURS integer-1 TO integer-2 … DEPENDING …` (§2023:13.18.38 general formats); `OCCURS n
        // DEPENDING` without TO was REFUSED by NarrowToDataDivisionFormats and binds here, under
        // that failed compile, with minimum 1 only so the rest of the entry still binds. Min feeds only the SR16
        // check and the later EC-BOUND-ODO bounds — allocation is ALWAYS Max (§2023:8.5.1.8).
        int min = !depending ? maxBound ?? 0
            : bounds.Length > 1 ? IntegerOperands.IntegerOperandValue(bounds[0], where) ?? 1
            : 1;
        // A refused integer-2 is reported already: the table recovers one occurrence above integer-1, which SR16 has nothing to say of.
        int max = maxBound ?? (depending ? min + 1 : min);
        // data-name-1 — a QUALIFIED-DATA-NAME through the ONE data-name-n capture. The whole
        // reference's GetText() stood here: `DEPENDING ON CNT OF G1` became the undefined name `CNTOFG1` (legal
        // source rejected), and `DEPENDING ON WS-TE (2)` drew "not defined" instead of §2023:13.18.38.3 SR2.
        WrittenDataName? dependingOperand = null;
        IReadOnlyList<int> dependingSubscripts = [];
        Core.DataReferenceContext? dependingWritten = null;
        if (depending && occ.dataReference() is { } depRef)
        {
            (dependingOperand, dependingSubscripts) = DataNameOperands.ClauseDataNameSubscripted(depRef, $"{where}: OCCURS DEPENDING ON",
                SubscriptedClauseOperand.OccursDependingOn,
                DataNameOperands.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:13.18.38.2 SR2)", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2023:13.18.38.3 SR2)"));
            dependingWritten = RunTimeSubscripted(depRef, SubscriptedClauseOperand.OccursDependingOn);
        }
        DiagnosticCursor dependingAt;
        using (Edition.At(occ.DEPENDING()?.Symbol)) dependingAt = Edition.Cursor;
        var spec = new OccursSpec
        {
            Min = min,
            Max = max,
            DependingOperand = dependingOperand,
            DependingAt = dependingAt,
            DependingOccurrence = dependingWritten is null ? ClauseOccurrence.Of(dependingSubscripts) : ClauseOccurrence.None,
            DependingWritten = dependingWritten,
        };
        spec.Keys.AddRange(keys);
        return spec;
    }

    /// <summary>⛔ THE DATA DIVISION'S OCCURS CLAUSE IS FORMAT 1, 2 OR 4 — NARROWED HERE FROM THE GRAMMAR'S SUPERSET.
    /// <c>occursClause</c> parses every phrase of every format optionally and Format 4's phrases in
    /// any order and number, so that the refusal can name the rule; the report section narrows the same parse to
    /// Format 3 (<c>ReportSectionBinder.cs#ReportOccursOf</c>), and this is the other arm. ISO §2023:13.18.38.2:
    /// <list type="bullet">
    /// <item>Format 2 prints <c>integer-1 TO integer-2 TIMES DEPENDING ON data-name-1</c> with nothing bracketed, so a
    /// TO without DEPENDING and a DEPENDING without TO are each in no data-division format (the bracketed
    /// <c>[ integer-1 TO ]</c> and <c>[ DEPENDING … ]</c> are Format 3's, the report writer's).</item>
    /// <item>STEP integer-3 exists only in Format 3.</item>
    /// <item>Format 4 prints <c>[ CAPACITY IN data-name-3 ] [ FROM integer-4 ] [ TO integer-5 ] [ INITIALIZED ]</c>:
    /// each phrase at most once, and — §2023:5.2.1, "The words, phrases, clauses, punctuation, and operands in each
    /// general format shall be written in the compilation group in the sequence given in the general format, unless
    /// otherwise specified by the rules of that format" — in that order. A repeated FROM is refused, not bound to its last value
    /// in silence.</item>
    /// </list>
    /// Each violation is COBOL2789; the entry still binds (under the failed compile) so its other clauses are
    /// checked.</summary>
    private static readonly string[] Format4PhraseNames = ["CAPACITY IN", "FROM", "TO", "INITIALIZED"];

    private void NarrowToDataDivisionFormats(Core.OccursClauseContext occ, string where)
    {
        void Refuse(Antlr4.Runtime.ParserRuleContext at, string what)
        {
            using var _ = Edition.At(at);
            Edition.Error(DiagnosticCatalog.OccursFormatNotPrinted, $"{where}: OCCURS clause — {what}");
        }
        if (occ.DYNAMIC() is not null)
        {
            static int Rank(Core.OccursDynamicPhraseContext p) =>
                p.CAPACITY() is not null ? 0 : p.FROM() is not null ? 1 : p.TO() is not null ? 2 : 3;
            var names = Format4PhraseNames;
            int last = -1;
            foreach (var ph in occ.occursDynamicPhrase())
            {
                int r = Rank(ph);
                if (r == last)
                    Refuse(ph, $"the {names[r]} phrase is written twice; Format 4 prints each of its phrases once "
                        + $"({Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.1", "§2023:13.18.38.2")}: OCCURS DYNAMIC [ CAPACITY IN data-name-3 ] [ FROM integer-4 ] "
                        + "[ TO integer-5 ] [ INITIALIZED ])");
                else if (r < last)
                    Refuse(ph, $"the {names[r]} phrase is written after the {names[last]} phrase; Format 4 prints "
                        + $"CAPACITY IN, FROM, TO, INITIALIZED in that order ({Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.1", "§2023:13.18.38.2")}), and \"The words, "
                        + "phrases, clauses, punctuation, and operands in each general format shall be written in the "
                        + $"compilation group in the sequence given in the general format\" ({EditionInfo.Designated(Edition.Edition.FormatSequenceRule)})");
                last = Math.Max(last, r);
            }
            return;
        }
        if (occ.occursStepPhrase() is { } step)
            Refuse(step, "the STEP phrase belongs only to the report-writer format, which a report group "
                + "description entry uses (" + Edition.Edition.CiteRule(
                    "§1985:VI.5.8.2: Format 1 is OCCURS integer-2 TIMES and Format 2 is OCCURS integer-1 TO integer-2 TIMES "
                    + "DEPENDING ON data-name-1, with no STEP phrase)",
                    "§2023:13.18.38.2 Format 3: OCCURS [ integer-1 TO ] integer-2 TIMES "
                    + "[ DEPENDING ON data-name-1 ] [ STEP integer-3 ])",
                    y2002: "§2002:13.16.36.1 Format 3: OCCURS [ integer-1 TO ] integer-2 TIMES "
                    + "[ DEPENDING ON data-name-1 ] [ STEP integer-3 ])",
                    y2014: "§2014:13.18.38.1 Format 3: OCCURS [ integer-1 TO ] integer-2 TIMES "
                    + "[ DEPENDING ON data-name-1 ] [ STEP integer-3 ])"));
        bool hasTo = occ.TO() is not null, depending = occ.DEPENDING() is not null;
        if (hasTo != depending)
            Refuse(occ, (hasTo ? "integer-1 TO integer-2 is written without DEPENDING ON data-name-1"
                               : "DEPENDING ON data-name-1 is written without integer-1 TO")
                + "; a data description entry's occurs-depending table is Format 2, which prints "
                + "\"OCCURS integer-1 TO integer-2 TIMES DEPENDING ON data-name-1\" with no part optional, and a fixed "
                + "table is Format 1, \"OCCURS integer-2 TIMES\" ("
                + Edition.Edition.CiteRule("§1985:VI.5.8.2", "§2023:13.18.38.2", y2002: "§2002:13.16.36.1", y2014: "§2014:13.18.38.1") + ")");
    }

    /// <summary>⛔ §2023:13.18.38.3 SR29: "The implementor shall specify a maximum permissible value for
    /// integer-4 and integer-5. Their values shall not exceed this maximum value." The maximum is the highest
    /// permissible occurrence number of a dynamic-capacity table, <c>CobolDynTable.MaxOccurrences</c>
    /// (docs/CONFORMANCE.md DOC-A.1-60), and a FROM / TO value above it is refused HERE — it would otherwise compile and
    /// give capacity 0, a table smaller than its written minimum. Returns null for a refused value, under an
    /// already-failed compile. A literal beyond the host limit of every integer-n was refused with its value before the bind
    /// (<c>IntegerOperandPass</c>, COBOL2427), so it is not reported again here.</summary>
    private int? DynamicBoundWithinMaximum(Core.OccursDynamicPhraseContext phrase, string which, Core.IntegerOperandContext operand, int v)
    {
        if (v <= WiseOwl.Cobol.Runtime.CobolDynTable<byte>.MaxOccurrences) return v;
        if (operand.integerLiteral() is { } literal && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.BeyondHostLimit(literal)) return null;
        using var _ = Edition.At(phrase);
        Edition.Error(DiagnosticCatalog.OccursDynamicBoundAboveMaximum,
            $"OCCURS DYNAMIC {which} {v}: the value exceeds this implementation's maximum of "
            + $"{WiseOwl.Cobol.Runtime.CobolDynTable<byte>.MaxOccurrences:N0} for integer-4 and integer-5 "
            + $"(WiseOwl COBOL's conformance statement, DOC-A.1-60); {Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR29", "§2023:13.18.38.3 SR29")}: \"Their values shall not exceed this maximum "
            + "value.\"");
        return null;
    }

    /// <summary>The name a <c>CAPACITY IN data-name-3</c> phrase DEFINES (ISO §2023:13.18.38.3 SR30 — "Data-name-3 shall
    /// not be defined elsewhere in the source element", i.e. the phrase is its definition), or null when the
    /// written operand is not a data-name. SR31 — "Data-name-3 shall not be subscripted" — and the §2023:8.4.2.2.2
    /// qualified-data-name shape are the <see cref="DataNameOperands.ClauseDataName"/> screen; a QUALIFIER is refused here too,
    /// because a defining occurrence names the register and SR30 itself supplies its qualification ("it shall be
    /// treated as though implicitly defined at the same level as the entry containing the OCCURS clause"). The
    /// capture was the whole reference's <c>GetText()</c>, so <c>CAPACITY IN CAP3 (1)</c> silently defined a
    /// register spelled <c>CAP3(1)</c>.</summary>
    private string? CapacityRegisterName(Core.DataReferenceContext capRef, string where)
    {
        var (name, quals) = DataNameOperands.ClauseDataName(capRef, $"{where}: OCCURS DYNAMIC CAPACITY IN", DataNameOperands.OperandSubscriptRule("", "", "\"Data-name-3 shall not be subscripted\" (ISO §2014:13.18.38.2 SR31)", "\"Data-name-3 shall not be subscripted\" (ISO §2023:13.18.38.3 SR31)"));
        if (State.Clauses.RefusedClauseOperands.Contains(name)) return null;
        if (quals.Count == 0) return name;
        using var _ = Edition.At(capRef);
        Edition.Error(DiagnosticCatalog.ClauseOperandNotADataName, $"{where}: OCCURS DYNAMIC CAPACITY IN "
            + $"'{WrittenSource.Of(capRef)}' is qualified; data-name-3 is DEFINED by the phrase ({Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR30", "§2023:13.18.38.3 SR30")}), "
            + "and a defining occurrence is a bare data-name whose qualification SR30 itself supplies");
        return null;
    }

    /// <summary>Is <paramref name="item"/> described in the data division of a CONTAINING program rather than this unit's own
    /// (§1985:VI.5.8.3 SR8/SR9; §2023:13.18.38.3 SR18/SR21: data-name-1 "shall reference a data item that is described in the
    /// same data division")? A contained program's binder inherits its containers' GLOBAL names before the OCCURS DEPENDING
    /// resolve (<see cref="InheritContainerGlobalData"/>), so data-name-1 can resolve to one.</summary>
    internal bool IsDescribedInContainer(DataItem item) =>
        State.Inherited.DataRoots.Any(r => ReferenceEquals(r.Root, item.Root));

}

/// <summary>⛔ THE ONE ADMISSION OF AN OCCURS DEPENDING ON OBJECT (ISO §2023:13.18.38.3 SR17: "Data-name-1 shall describe an
/// integer"; SR2: "Data-name-1 and data-name-2 shall not be subscripted"; SR20: data-name-1 "shall not occupy a byte
/// position within the range of the first byte position defined by the data description entry containing the OCCURS
/// clause and the last byte position defined by the record description entry containing that OCCURS clause"). <see cref="OccursSpec.Depending"/> records data-name-1 only when all three facts are false, so no consumer
/// of the link can cycle. Asked by the binder (<c>OdoResolvePass</c>, which also reports each fact) and by the
/// repository decoder (<c>RepositoryCodec</c>), which refuses a record whose link the rules forbid.
/// <para>COBOL-2002's SR2 says only "Data-name-1 and data-name-2 may be qualified." (§2002:13.16.36.2 SR2), so there data-name-1
/// may be a table element its subscripts select (<see cref="OccursSpec.DependingOccurrence"/>,
/// <see cref="SubscriptedClauseOperand.OccursDependingOn"/>): one occurrence, an elementary integer like any other counter, and
/// SR18's byte range is measured at that occurrence (§2002:13.16.36.2 SR18): at the one literal subscripts select, and over the counter
/// table's whole extent when a subscript is read at run time, since any occurrence may then be the one read.</para></summary>
internal readonly record struct DependingAdmission(bool NotInteger, bool UnselectedTableElement, bool InTableRange)
{
    /// <summary>The three facts of <paramref name="dep"/>, written with <paramref name="subscripts"/>, as the object of
    /// <paramref name="table"/>'s DEPENDING phrase. <see cref="UnselectedTableElement"/>: data-name-1 lies in a table and its
    /// subscripts do not select one occurrence of it (none written, or not one per OCCURS level).</summary>
    public static DependingAdmission Of(DataItem table, DataItem dep, ClauseOccurrence occurrence) =>
        new(dep.Pic is not { IsIntegerDescription: true }, dep.SubscriptArity != occurrence.Arity,
            DependingInsideTableRange(table, dep, occurrence));

    /// <summary>The link may be recorded.</summary>
    public bool Admitted => !NotInteger && !UnselectedTableElement && !InTableRange;

    /// <summary>⛔ §2023:13.18.38.3 SR20 over the record's STORAGE AREA, not its entry. The range is
    /// byte positions — from the table's first to its record's last — and a byte position belongs to an AREA, which
    /// more than one record description can describe: §2023:13.18.33.4 GR3, "Multiple level 1 entries subordinate to a FD
    /// or SD entry represent implicit redefinitions of the same area", and a level-1 REDEFINES. Such records share
    /// one <see cref="RedefinesClass"/> and each begins at the area's first byte, so a counter in a sibling record
    /// sits at its own record offset in the same area. The test compared record ROOTS and so let that counter
    /// through, though it overlays the table's bytes.
    /// <para>Within ONE record, leaf order IS byte order for the canonical storage, so the counter must lie strictly
    /// before the table: its LAST leaf, for data-name-1 "occupies" every byte position of its own extent, and a GROUP
    /// data-name-1 has no leaf of its own — one that contains the table (DEPENDING ON the record that holds it)
    /// occupies every byte of the range, and the test that looked for data-name-1 itself among the leaves passed it.
    /// Across the records of one area the counter's byte window is compared with the table's:
    /// its offset in its own record against the table's offset and its record's extent (the table at its maximum,
    /// §2023:8.5.1.8 — the allocation every record of the area is described against). A subscripted counter's window is the
    /// occurrence its subscripts select (<see cref="RecordLayout.OffsetOf(DataItem, IReadOnlyList{int})"/>); within one record
    /// every occurrence of a counter table lies at or after its first leaf and at or before its last, so the leaf test holds
    /// for each.</para></summary>
    private static bool DependingInsideTableRange(DataItem table, DataItem dep, ClauseOccurrence occurrence)
    {
        if (ReferenceEquals(dep.Root, table.Root))
        {
            var leaves = DataItem.LeavesOf(table.Root).ToList();
            int tableStart = leaves.FindIndex(l => OdoModel.IsWithin(l, table));
            int depLast = leaves.FindLastIndex(l => OdoModel.IsWithin(l, dep));
            return tableStart >= 0 && depLast >= tableStart;
        }
        if (dep.Root.Class is not { } area || !ReferenceEquals(table.Root.Class, area)) return false;
        if (RecordLayout.FirstOccurrenceOffsetOf(table) is not { } first) return false;
        // A run-time occurrence may be any one: its window is the counter table's whole extent, from its first occurrence to its last.
        var levels = dep.SubscriptLevels();
        IReadOnlyList<int> lowest = occurrence.Constants ?? [.. levels.Select(_ => 1)];
        IReadOnlyList<int> highest = occurrence.Constants ?? [.. levels.Select(l => l.Occurs ?? 1)];
        if (RecordLayout.OffsetOf(dep, lowest) is not { } at || RecordLayout.OffsetOf(dep, highest) is not { } last) return false;
        int recordEnd = RecordLayout.PhysicalWidth(table.Root);
        return at < recordEnd && last + RecordLayout.PhysicalOccurrenceWidth(dep) > first;
    }
}
