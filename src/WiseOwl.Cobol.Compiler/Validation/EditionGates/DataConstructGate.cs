// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolData.g4</c>: the file, record and data description entries, their clauses, and INITIALIZE.
/// <para>A data description clause is one alternative of <c>dataDescriptionClause</c>, so its parse node is the identity, and no
/// bound item is: <c>DataItem.IsBased</c> is reset for a LINKAGE item, <c>TypeRefName</c> is nulled when the type is expanded, the
/// PROPERTY identity is consumed by the property binder, and a TYPEDEF item leaves <c>ConformanceForest</c> when it is refused or
/// belongs to a method. <see cref="InGatedDataEntry"/> keeps each gate to the entries whose storage clauses the binder
/// reads.</para></summary>
internal sealed class DataConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.LabelRecordsClauseContext>(CheckLabelRecordsClause);
        map.On<CobolParserCore.ValueOfClauseContext>(CheckValueOfClause);
        map.On<CobolParserCore.DataRecordsClauseContext>(CheckDataRecordsClause);
        map.On<CobolParserCore.RecordClauseContext>(CheckRecordClause);
        map.On<CobolParserCore.UsageClauseContext>(CheckUsageClause);
        map.On<CobolParserCore.GlobalClauseContext>(CheckGlobalClause);
        map.On<CobolParserCore.BasedClauseContext>(CheckBasedClause);
        map.On<CobolParserCore.AlignedClauseContext>(CheckAlignedClause);
        map.On<CobolParserCore.GroupUsageClauseContext>(CheckGroupUsageClause);
        map.On<CobolParserCore.AnyLengthClauseContext>(CheckAnyLengthClause);
        map.On<CobolParserCore.DynamicLengthClauseContext>(CheckDynamicLengthClause);
        map.On<CobolParserCore.PictureClauseContext>(CheckPictureClause);
        map.On<CobolParserCore.ValueClauseContext>(CheckValueClause);
        map.On<CobolParserCore.ValueClauseFalsePhraseContext>(CheckValueClauseFalsePhrase);
        map.On<CobolParserCore.TypeClauseContext>(CheckTypeClause);
        map.On<CobolParserCore.PropertyClauseContext>(CheckPropertyClause);
        map.On<CobolParserCore.ConstantEntryBodyContext>(CheckConstantEntryBody);
        map.On<CobolParserCore.ConstantRecordClauseContext>(CheckConstantRecordClause);
        map.On<CobolParserCore.SameAsClauseContext>(CheckSameAsClause);
        map.On<CobolParserCore.TypedefClauseContext>(CheckTypedefClause);
        map.On<CobolParserCore.ExternalClauseContext>(CheckExternalClause);
        map.On<CobolParserCore.DataDescriptionEntryContext>(CheckDataDescriptionEntry);
        map.On<CobolParserCore.OccursClauseContext>(CheckOccursClause);
        map.On<CobolParserCore.FormatClauseContext>(CheckFormatClause);
        map.On<CobolParserCore.SelectWhenClauseContext>(CheckSelectWhenClause);
        map.On<CobolParserCore.CodeSetClauseContext>(CheckCodeSetClause);
        map.On<CobolParserCore.LocalStorageSectionContext>(CheckLocalStorageSection);
        map.On<CobolParserCore.InitializeStatementContext>(CheckInitializeStatement);
        map.On<CobolParserCore.InitializeCategoryNameContext>(CheckInitializeCategoryName);
        map.On<CobolParserCore.InitializeReplacingItemContext>(CheckInitializeReplacingItem);
    }

    /// <summary>LABEL RECORDS (FD) — obsolete '85 element DELETED by ISO/IEC 1989:2002; the 2023 FD clause
    /// set (§2023:13.18) has no LABEL clause.</summary>
    private void CheckLabelRecordsClause(CobolParserCore.LabelRecordsClauseContext ctx)
    {
        Check(Constructs.LabelRecordsRemoved2002, "the FD LABEL RECORDS clause");
    }

    /// <summary>VALUE OF (FD) — obsolete '85 label-field clause, deleted 2002.</summary>
    private void CheckValueOfClause(CobolParserCore.ValueOfClauseContext ctx)
    {
        Check(Constructs.ValueOfRemoved2002, "the FD VALUE OF clause");
    }

    /// <summary>DATA RECORDS (FD **and** SD — one grammar rule, so ONE enforcement site). Keeps its pinned
    /// 0873.</summary>
    private void CheckDataRecordsClause(CobolParserCore.DataRecordsClauseContext ctx)
    {
        Check(Constructs.DataRecordsRemoved2002, "the FD/SD DATA RECORDS clause");
    }

    /// <summary>The RECORD clause's BYTES spelling (ISO §2023:13.18.43.2, all three general formats; §2023:13.18.43.3
    /// SR2 <i>"The words BYTES and CHARACTERS are synonymous and may be used interchangeably"</i>) — a
    /// COBOL-2023 ADDITION, gated here so `--std 85/2002/2014` does not accept a construct the targeted
    /// standard does not contain.
    /// <para>⛔ THE EDITION FACT IS DERIVED, NOT ASSUMED. Annex E.3.3 item 13 lists BYTES
    /// among the words that "have either been added to the list of context-sensitive words or the context in
    /// which they are reserved has been expanded", and that sentence is an OR — but §2023:8.10 gives BYTES exactly
    /// ONE construct, the RECORD clause, so there is no earlier context for 2023 to have EXPANDED and the
    /// first arm is the one that applies. CONTINUE AFTER … SECONDS is the precedent: SECONDS is in the same
    /// item-13 list and its phrase is gated the same way.</para>
    /// <para>⚖ ONLY THE WORD IS GATED, on BOTH counts. CHARACTERS is 1985-continuous and ungated, so a
    /// program that spells the clause the old way is untouched at every edition; and BYTES stays a
    /// <c>nameSlot</c> user word in <c>cobol-words.json</c>, so `01 BYTES PIC X.` remains legal COBOL-85
    /// source — the gate is on the CLAUSE, never on the word (§2023:8.10: a context-sensitive word used where the
    /// format does not permit it "is treated as a user-defined word").</para>
    /// <para>ONE ARM COVERS FD AND SD, because <c>recordClause</c> is one grammar rule shared by the file
    /// description entry and the sort-merge file description entry — the DATA RECORDS precedent directly
    /// above.</para></summary>
    private void CheckRecordClause(CobolParserCore.RecordClauseContext ctx)
    {
        if (ctx.BYTES() is not null)
            Check(Constructs.RecordClauseBytes2023, "the RECORD clause's BYTES phrase");
    }

    /// <summary>USAGE … WITH NO SIGN (ISO §2023:13.18.60.4 GR11) — a COBOL-2023 addition. Recognition-based on the
    /// parsed noSignPhrase (NO SIGN is a modifier on Usage.Packed, which exists at every edition, so it cannot
    /// be keyed on the resolved Usage enum). The binder separately rejects NO SIGN on a non-Packed usage (1565)
    /// and an 'S' picture (SR31, 1566); this gate owns only the below-2023 introduction gate.
    /// <para>The USAGE clause's float FORMAT phrases (endianness-phrase / encoding-phrase, ISO §2023:13.18.60.2
    /// general format) are a COBOL-2014 addition and gate from the SAME check — a disjoint alternative, the
    /// STOP-statement precedent. Recognition-based for the same reason: the phrase is a MODIFIER, and the
    /// grammar tolerates it after any usageKeyword (the binder narrows — COBOL1716/1717/1718), so the
    /// resolved Usage enum cannot key it. A below-2014 program that writes it on a standard float usage draws
    /// this gate AND the usage keyword's own (usage-float-binary32-2014 etc.): two distinct 2014 language
    /// elements were written, and Annex A.3 item 18 names the phrase separately from item 17's usages.</para>
    /// <para>⛔ EACH PHRASE IS GATED ON THE USAGES THAT PRINT IT ALONE. On any other usage no edition has the construct, so
    /// "requires COBOL-2023" would be false of it; the binder's one screen refuses the phrase there by its own code
    /// (<see cref="UsageClauseRules.UsagePrints"/> asks that screen's table), and it is the one report.</para></summary>
    private void CheckUsageClause(CobolParserCore.UsageClauseContext ctx)
    {
        if (ctx.noSignPhrase() is not null && UsageClauseRules.UsagePrints(ctx, UsagePhrase.NoSign))
            Check(Constructs.UsagePackedNoSign2023, "USAGE PACKED-DECIMAL WITH NO SIGN");
        if (Array.Exists(ctx.floatFormatPhrase(), p =>
                UsageClauseRules.UsagePrints(ctx, p.encodingPhrase() is null ? UsagePhrase.Endianness : UsagePhrase.Encoding)))
            Check(Constructs.UsageFloatFormatPhrase2014,
                "the USAGE clause's endianness-phrase / encoding-phrase");
    }

    /// <summary>F.2 item 61: "The GLOBAL clause may be specified in level 1 data description entries in the linkage
    /// section." The item's subject is the DATA DESCRIPTION entry, so the gate asks the clause's host: the one
    /// <c>globalClause</c> is also a constant entry's, and a constant entry is not one.</summary>
    private void CheckGlobalClause(CobolParserCore.GlobalClauseContext ctx)
    {
        if (ctx.Parent is CobolParserCore.DataDescriptionClauseContext && HasAncestor<CobolParserCore.LinkageSectionContext>(ctx))
            Check(Constructs.LinkageGlobal2002, "the GLOBAL clause in the linkage section");
    }

    private static bool HasAncestor<T>(Antlr4.Runtime.RuleContext ctx) where T : Antlr4.Runtime.RuleContext
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is T) return true;
        return false;
    }

    /// <summary>The BASED clause (ISO §2023:13.18.5) — a COBOL-2002 introduction (a storage template with an implicit
    /// data-address pointer). The level-01/77 placement SR stays in the binder; this gate only names the edition.</summary>
    private void CheckBasedClause(CobolParserCore.BasedClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.BasedClause2002, "the BASED clause");
    }

    /// <summary>The ALIGNED clause (ISO §2023:13.18.1) — a COBOL-2002 introduction (§2023:8.9 reserves ALIGNED from 2002;
    /// it aligns a bit group item or elementary bit data item on the first bit of the first available byte,
    /// §2023:13.18.1.4 GR1). Parse-arm (recognition) like the BASED / ANY LENGTH gates: <c>DataItem.IsAligned</c> is
    /// CLEARED by <c>CheckAlignedClauses</c> on a §2023:13.18.1.3 SR1 violation, so a bound-arm home would drop the
    /// 0900 on exactly the declaration-error paths. The SR1 subject rule stays bind-time (COBOL1942) and the
    /// GR1/GR2 layout effect lives at the ONE bit-layout site.</summary>
    private void CheckAlignedClause(CobolParserCore.AlignedClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.AlignedClause2002, "the ALIGNED clause");
    }

    /// <summary>The GROUP-USAGE clause (ISO §2023:13.18.29) — a COBOL-2002 introduction (a bit group / national group,
    /// data-model design D20). SR1–SR3 stay in the binder (COBOL1653 + the shared §2023:13.18.60.4 GR1
    /// leaf conformance); this gate only names the edition.</summary>
    private void CheckGroupUsageClause(CobolParserCore.GroupUsageClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.GroupUsageClause2002, "the GROUP-USAGE clause");
    }

    /// <summary>The ANY LENGTH clause (ISO §2023:13.18.2) — a COBOL-2002 introduction (a LINKAGE item whose length
    /// tracks the corresponding argument at runtime, GR1). Parse-arm (recognition) like the BASED gate:
    /// <c>DataItem.IsAnyLength</c> is cleared by the binder on every SR1/SR2/SR3/SR4 shape violation, so a
    /// bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.2 placement SRs
    /// stay bind-time (DataEntryBinder.BindEntry + the unit/method sweeps).</summary>
    private void CheckAnyLengthClause(CobolParserCore.AnyLengthClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.AnyLengthClause2002, "the ANY LENGTH clause");
    }

    /// <summary>The DYNAMIC LENGTH clause (ISO §2023:8.5.1.10 / §2023:13.18.19) — a COBOL-2014 introduction (a
    /// variable-length, minimum-length-zero PIC X/N elementary string). Parse-arm (recognition) like the ANY
    /// LENGTH gate: <c>DataItem.IsDynamicLength</c> is cleared by the binder on every SR1/SR18 shape violation,
    /// so a bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.19.3 /
    /// §2023:13.16.3 SR18 shape SRs stay bind-time (DataEntryBinder.BindEntry, COBOL1561/1563/2258).</summary>
    private void CheckDynamicLengthClause(CobolParserCore.DynamicLengthClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.DynamicLengthItem2014, "the DYNAMIC LENGTH clause");
    }

    /// <summary>The PICTURE EDITING phrase (ISO §2023:13.18.40.2 Format 1) — a COBOL-2023 introduction (user-defined
    /// picture editing via the new reserved word EDITING; Annex E.3.3 item 19). Recognition-based on the presence
    /// of an <c>editingPhrase</c> under the picture clause: the phrase is a purely syntactic 2023 marker wherever
    /// it appears, and <c>PictureAnalyzer</c> RECOVERS the item on the render-staged (sign-control / multi-char /
    /// floating) forms, so a bound-arm gate would drop the 0900 on those paths. NOT <c>InGatedDataEntry</c>-guarded —
    /// unlike BASED/ANY LENGTH, a PICTURE clause legally carries EDITING in the report section too. Fires once per
    /// editing-bearing PICTURE clause; the §2023:13.18.40.3 SR8–SR25 shape rules stay bind-time (PictureAnalyzer,
    /// COBOL1591–1602).</summary>
    private void CheckPictureClause(CobolParserCore.PictureClauseContext ctx)
    {
        if (ctx.editingPhrase().Length > 0) Check(Constructs.PictureEditing2023, "the PICTURE EDITING phrase");
        // PICTURE format 2 (the LOCALE phrase, §2023:13.18.40.2) — a COBOL-2002 introduction with the locale
        // facility (A.4.9 item 8 T6). Recognition-based here in the PARSE arm because the
        // binder recovers/clears on every SR32–SR37 violation, so a bound-arm gate would drop the 0900 on
        // exactly those paths. NOT also in PicInfo.ConstructId — the two arms are disjoint by the class
        // contract and a double gate doubles the diagnostic.
        if (ctx.pictureLocalePhrase() is not null) Check(Constructs.PictureLocaleFormat22002, "the PICTURE LOCALE phrase (format 2)");
    }

    /// <summary>The Format 2 (table) VALUE clause (ISO §2023:13.18.40 → §2023:13.18.63.2) — a COBOL-2002 introduction
    /// (literals keyed to OCCURS occurrences by a mandatory FROM (subscript) phrase). Recognition-based on the
    /// presence of a <c>valueClauseTablePhrase</c>: the binder DROPS the table spec on every §2023:13.18.63.3 SR
    /// violation (no OCCURS, bad subscript, …), so a bound-arm gate would lose the 0900 on those paths — the
    /// TYPEDEF/ANY LENGTH drop-proof lesson. Fires once per written table VALUE; the SR16–SR23 shape rules stay
    /// bind-time (DataBinder, COBOL1585–1590).</summary>
    private void CheckValueClause(CobolParserCore.ValueClauseContext ctx)
    {
        if (ctx.valueClauseTablePhrase().Length > 0) Check(Constructs.ValueTableFormat2002, "the Format 2 (table) VALUE clause");
        // A report entry's VALUE clause is `VALUE IS literal-1` at COBOL-85 (§1985:XIII.3.22.2); ISO/IEC 1989:2002
        // 13.16.61.1 Format 4 adds the VALUES spelling (report-value-forms-2002). Its more-than-one
        // literal form needs a repeating entry (COBOL2012), each of which is already a 2002 form.
        if (ctx.VALUES() is { } values && InReportGroupEntry(ctx))
        {
            using var _ = Sink.At(values.Symbol);
            Check(Constructs.ReportValueForms2002, "the VALUES spelling of the VALUE clause (report group description)");
        }
        // ISO/IEC 1989:2002 Annex F.2 item 145: the data-item and table formats of the VALUE clause "may be specified
        // in data descriptions in the linkage section and in the file section and for items described with the
        // EXTERNAL clause" (value-clause-linkage-file-external-2002). A condition-name entry's
        // VALUE (level 88) is another format, outside InGatedDataEntry.
        if (InGatedDataEntry(ctx))
        {
            string? where = HasAncestor<CobolParserCore.LinkageSectionContext>(ctx) ? "the linkage section"
                : HasAncestor<CobolParserCore.FileSectionContext>(ctx) ? "the file section"
                : _inExternalRecord ? "an EXTERNAL data item" : null;
            if (where is not null)
                Check(Constructs.ValueClauseLinkageFileExternal2002, $"a VALUE clause in {where}");
        }
    }

    /// <summary>The Format 3 <c>[ WHEN SET TO FALSE IS literal-4 ]</c> phrase (ISO §2023:13.18.63.2 format 3) — a
    /// COBOL-2002 introduction, with the <c>SET … TO FALSE</c> arm it exists to feed (§2023:14.9.39.4 GR7 /
    /// §2023:13.18.63.4 GR20). Recognition-based on the dedicated <c>valueClauseFalsePhrase</c> node for the same
    /// drop-proof reason as the table format above: the binder abandons literal-4 on a §2023:13.18.63.3 SR2/SR4/SR5
    /// category violation and on a non-literal operand, so a bound-arm gate would lose the 0900 on exactly
    /// the paths that already went wrong..
    /// <para>The edge is QUOTED: COBOL-85's condition-name VALUE clause is Format 2 with no FALSE
    /// phrase (§1985:VI.5.15.5 GR2), §2002:13.16.61.3 GR17 places "the value of literal-4 from the FALSE phrase" in the
    /// conditional variable, and §2002:F.2 item 144 states the change ("The WHEN SET TO FALSE phrase allows
    /// specification of a FALSE condition value").</para></summary>
    private void CheckValueClauseFalsePhrase(CobolParserCore.ValueClauseFalsePhraseContext ctx)
    {
        Check(Constructs.ValueFalsePhrase2002, "the VALUE clause's WHEN SET TO FALSE phrase");
    }

    /// <summary>The TYPE [TO] type-name clause (ISO §2023:13.18.57 Format 1; the TYPEDEF family, §2023:13.18.58; D17) — a
    /// COBOL-2002 introduction. Fires once per written <c>TYPE</c> occurrence: the ExpandTypes clones are DataItem objects, not parse
    /// nodes, so a TYPEDEF referenced N times yields exactly N typeClause nodes. The §2023:13.18.57.3 placement SRs stay
    /// bind-time.</summary>
    private void CheckTypeClause(CobolParserCore.TypeClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.TypeClause2002, "the TYPE clause");
    }

    /// <summary>The PROPERTY clause (ISO §2023:13.18.42, OO) — a COBOL-2002 introduction. The OO property SEMANTICS
    /// are bound independently in <c>OoDataBinder.BindPropertyClauses</c> (which reads the propertyClause node
    /// directly), so the storage-clause loop does not touch it; this gate only gates the edition.</summary>
    private void CheckPropertyClause(CobolParserCore.PropertyClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.PropertyClause2002, "the PROPERTY clause");
    }

    /// <summary>A constant entry (ISO §2023:13.10 — <c>01 name CONSTANT …</c>) — a COBOL-2002 introduction.
    /// Recognition-based on the dedicated <c>constantEntryBody</c> alternative: the binder folds the entry
    /// into the compile-time constant table and produces NO DataItem (a bound-arm gate would have no node
    /// to key on), and a §2023:13.10 SR violation abandons the fold — so recognition is the drop-proof home
    /// (the TYPEDEF lesson). Fires once per written entry; the §2023:13.10 SRs stay bind-time
    /// (ConstantEntryBinder.cs, COBOL1547).</summary>
    private void CheckConstantEntryBody(CobolParserCore.ConstantEntryBodyContext ctx)
    {
        // The body has two hosts: a data description entry (through its body rule) and a report-section
        // constant entry (§2023:13.8.2) — the same entry, spelled under its own rule.
        CobolParserCore.DataNameContext? nameCtx = ctx.Parent switch
        {
            CobolParserCore.DataDescriptionBodyContext { Parent: CobolParserCore.DataDescriptionEntryContext e } => e.dataName(),
            CobolParserCore.ConstantEntryContext c => c.dataName(),
            _ => null,
        };
        string name = nameCtx?.GetText() ?? "?";
        Check(Constructs.ConstantEntry2002, $"the constant entry '{name}' (01 … CONSTANT)");
    }

    /// <summary>The CONSTANT RECORD clause (ISO §2023:13.18.15) — a COBOL-2014 introduction (a structured
    /// constant). Recognition-based like the BASED/ANY LENGTH gates: <c>DataItem.IsConstantRecord</c> is
    /// cleared by the binder on every §2023:13.16.3 SR3/SR6/SR13 shape violation, so a bound-arm home would drop
    /// the 0900 on exactly the declaration-error paths. The placement SRs stay bind-time (COBOL1549).</summary>
    private void CheckConstantRecordClause(CobolParserCore.ConstantRecordClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.ConstantRecord2014, "the CONSTANT RECORD clause");
    }

    /// <summary>The SAME AS clause (ISO §2023:13.18.49) — a COBOL-2002 introduction (the
    /// TYPEDEF-family data-description edge). Recognition-based (the typedefClause pattern): the subject's
    /// SameAs is nulled by ExpandSameAs during bind — and cleared entirely on a §2023:13.16.3 SR12
    /// composition violation — so a bound-arm gate would drop the 0900 on exactly those paths. One Check
    /// per written SAME AS clause.</summary>
    private void CheckSameAsClause(CobolParserCore.SameAsClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.SameAsClause2002, "the SAME AS clause");
    }

    /// <summary>The TYPEDEF [STRONG] clause (ISO §2023:13.18.58; D17) — a COBOL-2002 introduction (a type DECLARATION).
    /// Recognition-based, NOT bound-arm: the typedef ITEM is dropped
    /// from ConformanceForest whenever RegisterTypeDecl rejects it (unnamed/FILLER, duplicate type-name) or it
    /// binds into method LocalRoots/LinkageRoots, so a bound-arm gate would lose the 0900 on those declaration-error paths.
    /// The parse node is always present — one Check per written TYPEDEF.</summary>
    private void CheckTypedefClause(CobolParserCore.TypedefClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.TypedefDef2002, "the TYPEDEF clause");
    }

    /// <summary>An EXTERNAL type declaration (ISO §2023:13.18.22.3 SR1 "in level 1 type declarations"; §2023:13.18.58.3 SR3) —
    /// a COBOL-2023 introduction, strong or weak alike. §2002:13.14.2 SR5 and §2014:13.16.2 SR5 both read
    /// "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES, TYPEDEF, or BASED
    /// clause", so EXTERNAL and TYPEDEF in one entry is refused below 2023, whether or not the TYPEDEF is STRONG; 2023's
    /// §2023:13.16.3 SR5 drops TYPEDEF from that list and §2023:13.18.22.3 SR1 admits the type declaration. The strong
    /// form is additionally a 2023 novelty by Annex E.3.3 item 20 (E.2 item 10: "previously external items could not be
    /// strongly typed"), but the weak form is not valid in 2002 either (the sentence of §2023:13.18.58.3 SR3 is 2023's). Gate
    /// on the CO-OCCURRENCE of the EXTERNAL clause with a TYPEDEF clause on
    /// ONE dataDescriptionEntry. Recognition-based, keyed on the externalClause node (a bound-arm gate would lose the 0900
    /// whenever RegisterTypeDecl rejects the typedef). Fires once per
    /// written external type declaration.</summary>
    private void CheckExternalClause(CobolParserCore.ExternalClauseContext ctx)
    {
        if (InGatedDataEntry(ctx) && EntryHasTypedef(ctx))
            Check(Constructs.ExternalTypeDeclaration2023, "an EXTERNAL type declaration");
    }

    /// <summary>Whether the dataDescriptionEntry enclosing <paramref name="ctx"/> also carries a <c>TYPEDEF</c> clause
    /// (STRONG or not) — i.e. <paramref name="ctx"/> (an externalClause) sits on a type DECLARATION, not a plain
    /// external data item. externalClause and typedefClause are both <c>dataDescriptionClause</c> alternatives under the
    /// entry's <c>dataDescriptionClauses</c> list, so the sibling scan is over that list.</summary>
    private static bool EntryHasTypedef(Antlr4.Runtime.RuleContext ctx) =>
        EntryHasClause(ctx, c => c.typedefClause() is not null);

    /// <summary>Whether the data description entry being walked is part of the description or redefinition of an
    /// external data record (F.2 item 145's third subject). ⛔ THE RECORD, NOT THE ENTRY:
    /// §1985:VI.5.15.3 SR4 reads "The VALUE clause must not be specified in any entry which is part of the
    /// description or redefinition of an external data record", and §1985:X.4.5.3 SR3 "in any data description entry
    /// that includes, or is subordinate to an entry that includes, the EXTERNAL clause". EXTERNAL is written on a
    /// record description entry, the record's level-01 entry (§1985:X.4.5.3 SR1, SR2), so asking the VALUE clause's
    /// own entry let every subordinate entry through. The entries of a section are one flat list walked in order, so
    /// the record is the nearest level-01 or level-77 entry at or before this one: <see cref="CheckDataDescriptionEntry"/>
    /// decides it once per record and a VALUE clause reads the answer in O(1). (A backward scan of the section per
    /// VALUE clause would make the gate quadratic in the section's size at every edition.)</summary>
    private bool _inExternalRecord;

    /// <summary>The section whose level-01 records <see cref="_level01External"/> describes.</summary>
    private Antlr4.Runtime.RuleContext? _recordSection;

    /// <summary>For each level-01 record name seen so far in <see cref="_recordSection"/>, whether its nearest
    /// description is external: a level-01 REDEFINES names a record of its own section, and that record decides
    /// (§1985:VI.5.15.3 SR4's "redefinition").</summary>
    private readonly Dictionary<CobolName, bool> _level01External = [];

    private void CheckDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (!ReferenceEquals(ctx.Parent, _recordSection))
        {
            // A new section: no record of it is open yet, and its REDEFINES targets are its own records.
            _recordSection = ctx.Parent;
            _level01External.Clear();
            _inExternalRecord = false;
        }
        if (ctx.levelNumber().Value() is int level and (1 or 77))
        {
            _inExternalRecord = HasClause(ctx, c => c.externalClause() is not null)
                || (level == 1
                    && ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
                        ?.Select(c => c.redefinesClause()).FirstOrDefault(r => r is not null)
                        ?.dataReference().cobolWord() is { } redefined
                    && NameKeys.WordOf(redefined) is { } redefinedKey
                    && _level01External.TryGetValue(redefinedKey, out bool external) && external);
            if (level == 1 && ctx.dataName() is { } dataName && NameKeys.WordOf(dataName) is { } name)
                _level01External[name] = HasClause(ctx, c => c.externalClause() is not null);
        }
    }

    private static CobolParserCore.DataDescriptionEntryContext? EnclosingEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.DataDescriptionEntryContext e) return e;
        return null;
    }

    /// <summary>The one sibling scan over an entry's <c>dataDescriptionClauses</c> list.</summary>
    private static bool HasClause(CobolParserCore.DataDescriptionEntryContext e, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
        e.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()?.Any(test) ?? false;

    /// <summary>The one sibling scan over the enclosing entry's <c>dataDescriptionClauses</c> list.</summary>
    private static bool EntryHasClause(Antlr4.Runtime.RuleContext ctx, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
        EnclosingEntry(ctx) is { } e && HasClause(e, test);

    /// <summary>Whether <paramref name="ctx"/> (a data-description clause) sits inside a real
    /// <c>dataDescriptionEntry</c> whose level is NEITHER 66 nor 88 — i.e. exactly the entries the binder routes
    /// through <c>DataEntryBinder.BindEntry</c>'s storage-clause loop. It excludes two families:
    /// (1) a level-66 RENAMES / level-88 condition-name entry, which <c>BindEntries</c> intercepts BEFORE the
    /// clause loop (<c>lvl is 66 or 88</c> → continue), so a clause mis-attached to one is not gated; and (2) a report-group
    /// or screen-section entry, which reuse the
    /// SHARED <c>occursClause</c> rule (CobolReportWriter.g4 / CobolScreen.g4) but are bound by neither BindEntry
    /// nor <c>OdoBindOccursSpec</c> (report groups → COBOL0899; screen sections are unbound), so a bare tree walk would
    /// over-fire OCCURS DYNAMIC there. A POSITIVE "inside a gated data entry" test reproduces the binder's
    /// exact reach; the four data-only clauses (BASED/TYPE/PROPERTY/TYPEDEF, never shared with report/screen)
    /// always satisfy it.</summary>
    private static bool InGatedDataEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.DataDescriptionEntryContext e)
                return e.levelNumber().Value() is not (66 or 88);   // the value, as the binder reads it: `088` is a condition-name to both
        return false;   // no dataDescriptionEntry ancestor — a report-group / screen-section clause
    }

    /// <summary>The OCCURS DYNAMIC clause (a dynamic-capacity table, ISO §2023:13.18.38 Format 4; data-model D9) — a
    /// COBOL-2014 introduction. Gated on the DYNAMIC alternative of the shared <c>occursClause</c> rule (matching
    /// <c>OdoBindOccursSpec</c>'s <c>occ.DYNAMIC()</c> test), once per source clause; a fixed / Format-2 OCCURS is
    /// untouched. The <see cref="InGatedDataEntry"/> guard restricts firing to a DATA-description entry — the sole reach of
    /// <c>OdoBindOccursSpec</c> (called only from <c>BindEntry</c>): the same <c>occursClause</c>
    /// rule ALSO appears in report-group and screen-section entries, so a bare tree walk would over-fire there.</summary>
    private void CheckOccursClause(CobolParserCore.OccursClauseContext ctx)
    {
        if (ctx.DYNAMIC() is not null && InGatedDataEntry(ctx))
            Check(Constructs.OccursDynamic2014, "the OCCURS DYNAMIC clause");
        // The report-writer format (ISO §2023:13.18.38 format 3) is a COBOL-2002 introduction — the COBOL-85 report
        // group description entry had NO OCCURS clause, which is why its whole repeating-entry family
        // (multiple LINE/COLUMN, VARYING, PRESENT WHEN) gates at 2002 beside it. The shared `occursClause`
        // rule serves data, report-group and screen entries alike, so the check keys on the ANCESTOR rather than on any clause token.
        if (InReportGroupEntry(ctx))
            Check(Constructs.ReportOccurs2002, "the OCCURS clause (report group description)");
    }

    /// <summary>True when <paramref name="ctx"/> sits inside a REPORT GROUP description entry (ISO §2023:13.15) —
    /// the ancestor test the shared <c>occursClause</c> rule needs to tell a repeating report entry from a
    /// data-division or screen-section table.</summary>
    private static bool InReportGroupEntry(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.ReportGroupEntryContext) return true;
        return false;
    }

    /// <summary>The FD FORMAT clause (ISO §2023:13.18.24; ISO/IEC 1989:2002 §13.16.22) — a COBOL-2002 introduction: §2023:8.9 reserves FORMAT
    /// from 2002, and at COBOL-85 the word is a user-defined name. Parse-arm: the clause is recognised at the file description entry and
    /// its syntax rules are the binder's (<c>ResolveRecordFormatPass</c>).</summary>
    private void CheckFormatClause(CobolParserCore.FormatClauseContext ctx)
    {
        Check(Constructs.FormatClause2002, "the FORMAT clause");
    }

    /// <summary>The SELECT WHEN clause of a record description entry (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) — a COBOL-2002
    /// introduction. The level screen (SR1) and SR2 - SR6 are the binder's.</summary>
    private void CheckSelectWhenClause(CobolParserCore.SelectWhenClauseContext ctx)
    {
        if (InGatedDataEntry(ctx)) Check(Constructs.SelectWhenClause2002, "the SELECT WHEN clause");
    }

    /// <summary>The FD CODE-SET clause's NATIONAL half (ISO §2023:13.18.13.2) — alphabet-name-2 and the
    /// FOR phrases entered at 2002 with the national repertoire; the '85 format was the single-name IS form.</summary>
    private void CheckCodeSetClause(CobolParserCore.CodeSetClauseContext ctx)
    {
        if (ctx.codeSetForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
            Check(Constructs.CodeSetNational2002, "the CODE-SET national phrases (alphabet-name-2 / FOR)");
    }

    /// <summary>The LOCAL-STORAGE SECTION (ISO §2023:13.6 — automatic data) — a COBOL-2002 introduction. Fires on
    /// RECOGNITION wherever the shared <c>dataDivision</c> rule carries it (programs, functions, AND methods
    /// alike — a method occurrence below 2002 is already inside the gated class construct; the extra 0900 only
    /// sharpens the report, the ProcedureConstructGate.CheckUsingByValue posture). The §2023:13.6.4 GR1 activation-state semantics
    /// (automatic data — initial state on every activation, §2023:14.6.2.3.2) stay bind/emit-time
    /// (<c>ForestSlice.LocalStorageRoots</c>).</summary>
    private void CheckLocalStorageSection(CobolParserCore.LocalStorageSectionContext ctx)
    {
        Check(Constructs.LocalStorageSection2002, "the LOCAL-STORAGE SECTION");
    }

    /// <summary>The INITIALIZE post-85 surface (ISO §2023:14.9.20) — WITH FILLER / TO VALUE / TO DEFAULT / the
    /// THEN connective, each a 2002 introduction with its own pinned code (REPLACING itself is COBOL-85).</summary>
    private void CheckInitializeStatement(CobolParserCore.InitializeStatementContext ctx)
    {
        if (ctx.FILLER() is not null)
            Check(Constructs.InitializeFiller2002, "INITIALIZE … WITH FILLER");
        if (ctx.initializeCategoryToValue() is not null)
            Check(Constructs.InitializeToValue2002, "INITIALIZE … TO VALUE");
        if (ctx.initializeDefaultPhrase() is not null)
            Check(Constructs.InitializeToDefault2002, "INITIALIZE … TO DEFAULT");
        if (ctx.initializeReplacingPhrase()?.THEN() is not null)
            Check(Constructs.InitializeThenReplacing2002, "INITIALIZE … THEN REPLACING");
    }

    /// <summary>⛔ THE CATEGORY-NAME WORDS THAT POST-DATE COBOL-85 (ISO §2023:14.9.20.2 "where category-name is:").
    /// Eight of the printed thirteen entered with the editions that made their DATA CATEGORY
    /// possible, and §2023:8.9 reserves each word from exactly that edition — BOOLEAN, DATA-POINTER, NATIONAL,
    /// NATIONAL-EDITED, OBJECT-REFERENCE and PROGRAM-POINTER from 2002, FUNCTION-POINTER from 2014,
    /// MESSAGE-TAG from 2023 (tests/version-matrix/reserved-words.json).
    /// The five COBOL-85 words are ungated.
    /// <para>The gate is HERE and not in the grammar on purpose: a category-name slot can hold nothing but a
    /// category-name, so no user-defined word competes for it and there is nothing for a
    /// <c>userWordHere</c> predicate to disambiguate — a named COBOL0900 that says which edition
    /// introduced the word beats the "no viable alternative" a grammar predicate would produce.</para></summary>
    private void CheckInitializeCategoryName(CobolParserCore.InitializeCategoryNameContext ctx)
    {
        string? id =
            ctx.BOOLEAN() is not null || ctx.DATA_POINTER() is not null || ctx.NATIONAL() is not null
                || ctx.NATIONAL_EDITED() is not null || ctx.OBJECT_REFERENCE() is not null
                || ctx.PROGRAM_POINTER() is not null ? Constructs.InitializeCategory2002
            : ctx.FUNCTION_POINTER() is not null ? Constructs.InitializeCategory2014
            : ctx.MESSAGE_TAG() is not null ? Constructs.InitializeCategory2023
            : null;                                   // the COBOL-85 five: ALPHABETIC/ALPHANUMERIC[-EDITED]/NUMERIC[-EDITED]
        if (id is not null) Check(id, $"INITIALIZE category-name {WrittenSource.Of(ctx)}");
    }

    /// <summary>⛔ ONE CATEGORY PER REPLACING ITEM AT COBOL-85. §1985:VI.6.17.2 prints the five
    /// category words of a REPLACING item in plain braces with no choice indicators, and §1985:IV.2.1.4: "When
    /// braces, { } , enclose a portion of a general format, one of the options contained within the braces must be
    /// either explicitly specified or implicitly selected." The choice indicators that make a category-name a SET
    /// (ISO §2023:14.9.20.2, §2023:5.2.6.4) are in the ISO/IEC 1989:2002 format (14.8.19.1), so a REPLACING item
    /// naming two or more categories is the 2002 form: the second word is where the 1985 item ends. Asked of the
    /// REPLACING item only — the VALUE phrase's category-name is a 2002 phrase whole (initialize-to-value-2002).</summary>
    private void CheckInitializeReplacingItem(CobolParserCore.InitializeReplacingItemContext ctx)
    {
        if (ctx.initializeCategory()?.initializeCategoryName() is { Length: > 1 } names)
        {
            using var _ = Sink.At(names[1]);
            Check(Constructs.InitializeReplacingCategorySet2002,
                $"INITIALIZE REPLACING {WrittenSource.Of(ctx.initializeCategory())} DATA, more than one category in one item");
        }
    }
}
