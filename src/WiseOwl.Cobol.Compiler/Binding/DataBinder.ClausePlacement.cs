// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The SHAPE of a data-description clause-placement rule — what §2023:13.16.3 and the clauses' own syntax
/// rules restrict about WHERE a clause may be written, independent of what the clause means.</summary>
internal enum ClausePlacementKind
{
    /// <summary>Only on an entry with no subordinate entries (§2023:8.5.1.3.1's "not further subdivided"). Decidable
    /// only over the finished forest — the subordinates are not parsed when the entry binds.</summary>
    ElementaryOnly,
    /// <summary>Only at the level-numbers <see cref="ClausePlacementRule.ResidenceLevels"/> admits (level 1 when
    /// the row names none), and only in the sections <see cref="ClausePlacementRule.Sections"/> names — one rule
    /// because every such sentence in the standard states both halves together.</summary>
    Residence,
    /// <summary>Only with the data-name format of the entry-name clause (never FILLER, never omitted).</summary>
    DataNameRequired,
    /// <summary>Never in an entry whose level-number is one of <see cref="ClausePlacementRule.Levels"/> — the
    /// "shall not be specified in a data description entry that has a level-number of …" shape.</summary>
    NotAtLevel,
    /// <summary>Never in the same entry as any clause of <see cref="ClausePlacementRule.Excluded"/>.</summary>
    NotWith,
}

/// <summary>The sections a <see cref="ClausePlacementKind.Residence"/> rule admits, one bit per
/// <see cref="EntrySection"/>. ⛔ THERE IS NO "ALL": a residence sentence lists its sections, the row lists the same ones, and a
/// section added later is refused by every row until a sentence admits it. An `All` widened the GLOBAL row silently when the communication
/// section arrived (kb/Work PB4677).</summary>
[Flags]
internal enum EntrySections
{
    None = 0,
    WorkingStorage = 1 << (int)EntrySection.WorkingStorage,
    LocalStorage = 1 << (int)EntrySection.LocalStorage,
    Linkage = 1 << (int)EntrySection.Linkage,
    File = 1 << (int)EntrySection.File,
    Communication = 1 << (int)EntrySection.Communication,
}

/// <summary>One placement rule, transcribed from its sentence. <see cref="Clauses"/> is the SUBJECT set (every
/// clause the sentence restricts), <see cref="Rule"/> the citation and <see cref="Sentence"/> the rule's own
/// words, which is what the diagnostic quotes. <see cref="TypeDeclarationInAnySection"/> is §2023:13.18.22.3 SR1's
/// third residence — "in level 1 type declarations", which names no section. <see cref="Levels"/> is the level-number
/// set a <see cref="ClausePlacementKind.NotAtLevel"/> rule forbids; it is stated whole as the sentence states it, so
/// a level the entry binder never sees here (66 and 88 are RENAMES and condition-name entries) is still in the row.
/// <see cref="ResidenceLevels"/> is the OPPOSITE set — the level-numbers a <see cref="ClausePlacementKind.Residence"/>
/// rule ADMITS; null is level 1 alone, which is what every residence sentence says but §2023:13.16.3 SR16's ("The level
/// number of such data description entries shall be 1 or 77").</summary>
internal sealed record ClausePlacementRule(
    DataClauseKind Clauses, ClausePlacementKind Kind, string Rule, string Sentence, DiagnosticDescriptor Code,
    DataClauseKind Excluded = DataClauseKind.None, EntrySections Sections = EntrySections.None,
    bool TypeDeclarationInAnySection = false, IReadOnlyList<int>? Levels = null,
    IReadOnlyList<int>? ResidenceLevels = null, string? Rule1985 = null, string? Sentence1985 = null)
{
    /// <summary>⛔ The rule's citation in the edition in force (kb/Work PB4950): <see cref="Rule1985"/> at COBOL-85 where
    /// ANSI X3.23-1985 states the rule, else <see cref="Rule"/>.</summary>
    public string RuleIn(WiseOwl.Cobol.Editions.EditionInfo edition) => edition.Cite(Rule1985 ?? Rule, Rule);

    /// <summary>The rule's own words in the edition in force: the 1985 sentence at COBOL-85 where the row carries one.</summary>
    public string SentenceIn(WiseOwl.Cobol.Editions.EditionInfo edition) => edition.Cite(Sentence1985 ?? Sentence, Sentence);

    /// <summary>Why an entry at <paramref name="level"/> in <paramref name="section"/> breaks this
    /// <see cref="ClausePlacementKind.Residence"/> row, in words for the diagnostic — or null when it does not.
    /// ⛔ THE ONE residence test: <c>DataBinder.ScreenClausePlacement</c> asks it of a WRITTEN clause and
    /// <c>TypeExpansion.ScreenComposedBased</c> of a BASED clause a TYPE or SAME AS clause composed into the entry, so
    /// the two arms cannot hold different halves of one sentence (kb/Work PB516: the SECTION half of SR16 was asked
    /// by neither). <paramref name="section"/> is null for an entry no section describes (a compiler temporary).</summary>
    public string? ResidenceFault(int level, EntrySection? section, bool isTypeDeclaration)
    {
        if (ResidenceLevels is { } admitted ? !admitted.Contains(level) : level != 1)
            return $"this entry's level-number is {level:00}";
        if (section is { } s && (Sections & (EntrySections)(1 << (int)s)) == 0
            && !(TypeDeclarationInAnySection && isTypeDeclaration))
            return $"this entry is in the {s.Words()}";
        return null;
    }
}

/// <summary>
/// ⛔ <b>THE DATA-DESCRIPTION CLAUSE-PLACEMENT SCREEN — one table, two sites, no private copies</b>
/// (kb/Work PB507 / PB512 / PB518 / PB519).
///
/// <para><b>Why a table.</b> Every rule here has the same shape — "clause C may be specified only
/// {for an elementary item | at level 1 in sections S | with a data-name | without clause D}" — and before this
/// file the shape had been written down as a scatter of ad-hoc checks that each covered one clause: PICTURE's
/// elementary-only rule had a screen (COBOL2191) while JUSTIFIED and BLANK WHEN ZERO, named in the SAME
/// sentence (§2023:13.16.3 SR11), had none; BASED×EXTERNAL was refused while REDEFINES×EXTERNAL, named in the SAME
/// sentence (SR5), was not; and the EXTERNAL/GLOBAL level and entry-name rules lived only as <c>continue</c>
/// filters inside the post-bind registration scan, so a misplaced clause was silently ANNULLED rather than
/// reported. Each was the two-arm defect: one arm of a sentence enforced, its sibling not.</para>
///
/// <para><b>The two sites.</b> The entry-local rows (<see cref="ClausePlacementKind.Residence"/>,
/// <see cref="ClausePlacementKind.DataNameRequired"/>, <see cref="ClausePlacementKind.NotWith"/>) run in
/// <c>BindEntry</c> through <see cref="ScreenClausePlacement"/>, where the level-number, the entry-name, the
/// section and the WRITTEN clause set (<see cref="DataClauseKind"/>) are all known. The
/// <see cref="ClausePlacementKind.ElementaryOnly"/> rows run over the finished forest
/// (<see cref="CheckElementaryOnlyClauses"/>), because whether an entry has subordinates is not known until
/// the entries after it are bound.</para>
///
/// <para><b>Recovery is REFUSAL of the clause, and the refusal is load-bearing.</b> A refused EXTERNAL or GLOBAL
/// clause never reaches <see cref="DataItem.HasExternalClause"/> / <see cref="DataItem.HasGlobalClause"/>, which
/// are the ONLY inputs of the run-unit re-basing and the global-name registration
/// (<c>CallBindExternalAndGlobal</c>). That is what closes PB519's runtime arm: an EXTERNAL clause on a
/// REDEFINES entry used to fold the redefines ANCHOR onto the external cell and discard the anchor's VALUE.</para>
///
/// <para><b>The table is total over the clause vocabulary.</b> <see cref="PlacementAnsweredElsewhere"/> names,
/// for every <see cref="DataClauseKind"/> with no row here, where its placement rule IS enforced (or that
/// §2023:13.16.3 states none). <c>DataClausePlacementDriftTests</c> is red when a clause kind is in neither, so a
/// clause added to the grammar forces the question "where may it be written?" rather than inheriting silence.</para>
/// </summary>
internal static class ClausePlacementRules
{
    /// <summary>The rules, in §2023:13.16.3 order where they come from §2023:13.16.3.</summary>
    public static readonly IReadOnlyList<ClausePlacementRule> Rules =
    [
        // §2023:13.18.40.3 SR1 — the PICTURE row predates the table (kb/Work PB527) and keeps its own code.
        new(DataClauseKind.Picture, ClausePlacementKind.ElementaryOnly, "§2023:13.18.40.3 SR1",
            "The PICTURE clause may be specified only at the elementary level.",
            DiagnosticCatalog.PictureAtElementaryLevel,
            Rule1985: "§1985:VI.5.9.3 SR1", Sentence1985: "A PICTURE clause can be specified only at the elementary item level."),
        // §2023:13.16.3 SR11 (restated for JUSTIFIED by §2023:13.18.32.3 SR1) — kb/Work PB512. COBOL-85 states it once for the
        // two clauses, with SYNCHRONIZED beside them (§1985:VI.5.3.4 GR1; kb/Work PB5993).
        new(DataClauseKind.Justified | DataClauseKind.BlankWhenZero, ClausePlacementKind.ElementaryOnly,
            "§2023:13.16.3 SR11",
            "The PICTURE, JUSTIFIED, and BLANK WHEN ZERO clauses may be specified only for an elementary data item.",
            DiagnosticCatalog.ClauseElementaryOnly,
            Rule1985: "§1985:VI.5.3.4 GR1",
            Sentence1985: "The clauses SYNCHRONIZED, PICTURE, JUSTIFIED, and BLANK WHEN ZERO must not be specified except for an elementary data item."),
        // §2023:13.16.3 SR5 — kb/Work PB519. The BASED half used to be a private arm of the BASED block.
        new(DataClauseKind.External, ClausePlacementKind.NotWith, "§2023:13.16.3 SR5",
            "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES or "
            + "BASED clause.",
            DiagnosticCatalog.DataClausePlacement, Excluded: DataClauseKind.Redefines | DataClauseKind.Based,
            // BASED is not in 1985, so its half of the sentence has no 1985 counterpart; the REDEFINES half is IPC SR3.
            Rule1985: "§1985:X.4.3.3 SR3",
            Sentence1985: "The EXTERNAL clause and the REDEFINES clause must not be specified in the same data description entry."),
        // §2023:13.16.3 SR6 with §2023:13.18.27.3 SR1b — kb/Work PB518.
        new(DataClauseKind.Global, ClausePlacementKind.Residence, "§2023:13.16.3 SR6 / §2023:13.18.27.3 SR1b",
            "A data description entry whose level-number is 1 that is specified in the file, working-storage, "
            + "local-storage, or linkage section.",
            DiagnosticCatalog.DataClausePlacement,
            Sections: EntrySections.File | EntrySections.WorkingStorage | EntrySections.LocalStorage | EntrySections.Linkage,
            // The GLOBAL clause's own SR1 states both halves at 85, the level and the sections; the data description skeleton's
            // X.4.3.3 SR4 states the level alone, so a GLOBAL record of the communication section cited it wrongly (kb/Work PB6010).
            Rule1985: "§1985:X.4.6.3 SR1",
            Sentence1985: "The GLOBAL clause may be specified only in data description entries whose level-number is 01 in the "
                + "File Section or the Working-Storage Section, file description entries, or report description entries."),
        // §2023:13.18.22.3 SR1 — PB518's sibling: the registration scan's `externalLegal` filter was its only site.
        new(DataClauseKind.External, ClausePlacementKind.Residence, "§2023:13.18.22.3 SR1",
            "The EXTERNAL clause may be specified only in file description entries, in level 1 data description "
            + "entries in the working-storage section, and in level 1 type declarations.",
            DiagnosticCatalog.DataClausePlacement, Sections: EntrySections.WorkingStorage,
            TypeDeclarationInAnySection: true, Rule1985: "§1985:X.4.3.3 SR2",
            Sentence1985: "The EXTERNAL clause may be specified only in data description entries in the Working-Storage Section whose level-number is 01."),
        // §2023:13.16.3 SR16 — kb/Work PB516. Both sentences in one row: the level half used to be a private arm of the
        // BASED block and the SECTION half was asked by nothing, so `FD F. 01 R BASED PIC X(10).` compiled — a
        // record area the file subsystem fills, described at once as an unallocated template. The TYPE / SAME AS
        // composed BASED asks the same row (TypeExpansion.ScreenComposedBased, ResidenceFault).
        new(DataClauseKind.Based, ClausePlacementKind.Residence, "§2023:13.16.3 SR16",
            "The BASED clause may be specified only in data description entries in the linkage section, in the "
            + "working-storage section, and in the local-storage section. The level number of such data description "
            + "entries shall be 1 or 77.",
            DiagnosticCatalog.DataClausePlacement,
            Sections: EntrySections.Linkage | EntrySections.WorkingStorage | EntrySections.LocalStorage,
            ResidenceLevels: [1, 77]),
        // §2023:13.16.3 SR21 — kb/Work PB1273. It was a private arm of the OO pass, which walks only the object/factory
        // working storage it synthesizes accessors for, so the refusal hung on SR1's placement being right.
        new(DataClauseKind.Property, ClausePlacementKind.NotWith, "§2023:13.16.3 SR21",
            "The PROPERTY clause shall not be specified in the same data description entry as: a) a BASED clause, "
            + "b) a TYPEDEF clause.",
            DiagnosticCatalog.PropertyWithBasedOrTypedef, Excluded: DataClauseKind.Based | DataClauseKind.Typedef),
        // §2023:13.18.42.3 SR3's ELEMENTARY half — kb/Work PB1273. Its qualification half ("whose name does not require
        // qualification for uniqueness of reference") asks the object's whole name space and is
        // OoDataBinder.BindPropertyClauses'; SR1 (object / factory working storage only) is BindEntry's, because its axis is
        // the source element, not the section.
        new(DataClauseKind.Property, ClausePlacementKind.ElementaryOnly, "§2023:13.18.42.3 SR3",
            "The PROPERTY clause may be specified only for an elementary item whose name does not require "
            + "qualification for uniqueness of reference.",
            DiagnosticCatalog.PropertyClauseRule),
        // §2023:13.18.38.3 SR1a) — kb/Work PB1260. The OCCURS clause's level rule: no table at level 01 or 77 (66 and 88 are
        // the same sentence; they reach the binder as RENAMES / condition-name entries, which carry no OCCURS clause,
        // and the grammar refuses the clause there). Level 01 is the one an entry binder SEES: `01 A PIC X OCCURS 3`
        // compiled as a table. The sibling SR1 b) (an occurs-depending table subordinate to the OCCURS entry) and SR10
        // (seven subscripts) need the finished forest and are OdoResolve's.
        new(DataClauseKind.Occurs, ClausePlacementKind.NotAtLevel, "§2023:13.18.38.3 SR1 a)",
            "The OCCURS clause shall not be specified in a data description entry that: a) Has a level-number of 01, "
            + "66, 77, or 88",
            DiagnosticCatalog.DataClausePlacement, Levels: [1, 66, 77, 88],
            Rule1985: "§1985:VI.5.8.3 SR1",   // the quotation is SR1's lead-in with its item a
            Sentence1985: "The OCCURS clause must not be specified in a data description entry that: a. Has a level-number of 01, 66, 77, or 88"),
        // §2023:13.16.3 SR7 — kb/Work PB518. The FD-record half is ScreenFileRecordEntryNames.
        new(DataClauseKind.External | DataClauseKind.Global, ClausePlacementKind.DataNameRequired, "§2023:13.16.3 SR7",
            "The data-name format of the entry-name clause shall be specified for any entry containing the GLOBAL "
            + "or EXTERNAL clause, or for record descriptions associated with a file description entry that "
            + "contains the EXTERNAL or GLOBAL clause.",
            DiagnosticCatalog.DataClausePlacement, Rule1985: "§1985:X.4.3.3 SR5",
            Sentence1985: "Data-name-1 must be specified for any entry containing the GLOBAL or EXTERNAL clause, or for record descriptions associated with a file description entry which contains the EXTERNAL or GLOBAL clause."),
    ];

    /// <summary>Every clause kind with NO row above, and where its placement is answered. ⛔ Not a work list:
    /// each entry names an EXISTING enforcement site or states that §2023:13.16.3 / the clause's own syntax rules
    /// restrict nothing about placement. <c>DataClausePlacementDriftTests</c> requires every
    /// <see cref="DataClauseKind"/> to be in exactly one of the two.</summary>
    public static readonly IReadOnlyDictionary<DataClauseKind, string> PlacementAnsweredElsewhere =
        new Dictionary<DataClauseKind, string>
        {
            [DataClauseKind.Usage] = "no placement rule — group or elementary (§2023:13.18.60.4 GR1 inheritance)",
            [DataClauseKind.Redefines] = "§2023:13.18.44.3 — ScreenLeadingClausePosition (position) / ScreenRedefinesEntry (Passes/ResolveRedefinesPass.cs: level, file-section, size, alignment)",
            [DataClauseKind.Value] = "§2023:13.18.63.3 — ScreenValueLiteral / CheckGroupValueDeclarations",
            [DataClauseKind.Sign] = "§2023:13.18.52.3 — InheritSignClauses (group and elementary both legal)",
            [DataClauseKind.Synchronized] = "§2023:13.18.55 — group legal at 2023 (GateSynchronizedGroup)",
            [DataClauseKind.Aligned] = "§2023:13.18.1.3 SR1 — CheckAlignedClauses",
            [DataClauseKind.ConstantRecord] = "§2023:13.16.3 SR6 / §2023:13.18.15.3 SR1 — BindEntry's CONSTANT RECORD block and BindEntries",
            [DataClauseKind.Type] = "§2023:13.16.3 SR14 — ScreenReferenceComposition",
            [DataClauseKind.Typedef] = "§2023:13.16.3 SR15 — RegisterTypeDecl and BindEntries (level 1, data-name); SR4 — ScreenLeadingClausePosition (first clause)",
            [DataClauseKind.SameAs] = "§2023:13.16.3 SR12 — ScreenReferenceComposition",
            [DataClauseKind.AnyLength] = "§2023:13.18.2.3 — ProcedureHeaderBinder.SweepAnyLength (linkage, elementary)",
            [DataClauseKind.DynamicLength] = "§2023:13.18.19.3 — BindEntry's DYNAMIC LENGTH block",
            [DataClauseKind.GroupUsage] = "§2023:13.18.29.3 SR1 — UsageInheritanceGroup / UsageInheritanceElementary",
            [DataClauseKind.SelectWhen] = "§2023:13.18.51.3 SR1 — DataBinder.BindSelectWhen (level 01 only); SR2 - SR6 are ResolveRecordFormatPass's",
            [DataClauseKind.Validation] = "§2023:13.18.64 family — validation clauses have no §2023:13.16.3 placement rule",
            [DataClauseKind.Unrecognized] = "not a clause — refused by name (COBOL1941)",
        };
}

public sealed partial class DataBinder
{
    /// <summary>The entry-local rows of <see cref="ClausePlacementRules.Rules"/>, applied to one data description
    /// entry. Returns the clauses REFUSED — the caller drops each one's effect, so a refused clause binds as
    /// though it had not been written, under an already-failed compile. One diagnostic per violated rule.</summary>
    private DataClauseKind ScreenClausePlacement(DataClauseKind written, int level, bool isFiller,
        EntrySection section, string entryWhere)
    {
        var refused = DataClauseKind.None;
        foreach (var rule in ClausePlacementRules.Rules)
        {
            var subject = written & rule.Clauses;
            if (subject == DataClauseKind.None) continue;
            string? why = rule.Kind switch
            {
                // Level 77 is not level 1: §2023:13.16.3 SR1 lists them as distinct level-numbers, and a residence
                // sentence admits 77 only where it says so (SR16 — the row's ResidenceLevels).
                ClausePlacementKind.Residence =>
                    rule.ResidenceFault(level, section, (written & DataClauseKind.Typedef) != 0),
                ClausePlacementKind.NotAtLevel when rule.Levels!.Contains(level) =>
                    $"this entry's level-number is {level:00}",
                ClausePlacementKind.DataNameRequired when isFiller =>
                    "this entry has no data-name (the FILLER format of the entry-name clause, written or implied)",
                ClausePlacementKind.NotWith when (written & rule.Excluded) is var bad && bad != DataClauseKind.None =>
                    $"this entry also specifies {DataClauseKinds.Name(bad)}",
                _ => null,
            };
            if (why is null) continue;
            bool one = (subject & (subject - 1)) == 0;
            Edition.Error(rule.Code, $"{entryWhere}: the {DataClauseKinds.Name(subject)} clause{(one ? " is" : "s are")} "
                + $"not admitted here — {why}. \"{rule.SentenceIn(Edition.Edition)}\" ({EditionInfo.Designated(rule.RuleIn(Edition.Edition))})");
            refused |= subject;
        }
        return refused;
    }

    /// <summary>⛔ §2023:13.16.3 SR12 and SR14 — THE REFERENCE-COMPOSITION SCREEN, the twin pair over the WRITTEN clause set
    /// (kb/Work PB487): a SAME AS or TYPE clause shall share its entry with only the clauses
    /// <see cref="DataClauseKinds.SameAsCoPermitted"/> / <see cref="DataClauseKinds.TypeCoPermitted"/> name. Returns
    /// the clauses REFUSED, one diagnostic per violated rule, and the caller DROPS each refused clause's effect
    /// (the <see cref="ScreenClausePlacement"/> discipline).
    /// <para>⛔ <b>The recovery drops the co-clauses and KEEPS the reference</b> (kb/Work PB4602). The entry's
    /// description is the referenced one (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1/GR2), and it is the co-clause that is
    /// wrong, so the written TYPE / SAME AS name stays and the entry expands as a legal one would. The former
    /// recovery cleared the REFERENCE: the entry reached the later screens as a PICTURE-less leaf, so
    /// <c>01 X TYPE T ALIGNED.</c> drew COBOL1942 and COBOL0881 beside the one real refusal, COBOL2150. Dropping the
    /// co-clause is also what makes <c>CopyEntryDescription</c>'s receiver-wins copy (<c>to.Pic ??= from.Pic</c>)
    /// safe: the subject owns none of the clauses that copy carries (kb/Work PB513) — an illegal PICTURE / USAGE /
    /// REDEFINES can no longer DISCARD the type's declared description.</para>
    /// <para>⛔ <b>What is dropped is the DESCRIPTION, never the ROLE.</b> SR12 also names TYPEDEF, BASED and PROPERTY as
    /// refused beside SAME AS, and each is reported, but <see cref="DataClauseKinds.EntryRoleClauses"/> are not part of
    /// the description the copy supplies and a reference to the entry depends on them (<c>01 Y TYPE X</c> needs X's
    /// TYPEDEF; <c>ALLOCATE X</c> needs its BASED): dropping them moved the false diagnostic from the entry to every
    /// reference to it.</para>
    /// <para>When one entry writes BOTH clauses each rule is violated and each is reported, but the recovery keeps
    /// SAME AS (SR12 refuses TYPE, and SR14 does not refuse SAME AS) so the entry still has a description to expand.</para></summary>
    private DataClauseKind ScreenReferenceComposition(DataClauseKind written, string entryWhere)
    {
        var refused = DataClauseKind.None;
        if ((written & DataClauseKind.SameAs) != 0
            && (written & ~(DataClauseKind.SameAs | DataClauseKinds.SameAsCoPermitted)) is var sameAsBad
            && sameAsBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticCatalog.SameAsEntryRule, $"{entryWhere}: the SAME AS clause shall not be "
                + "specified in the same data description entry with any clauses except CONSTANT RECORD, "
                + "entry-name, EXTERNAL, GLOBAL, level-number, and OCCURS (ISO §2023:13.16.3 SR12); this entry also "
                + $"specifies {DataClauseKinds.Name(sameAsBad)}");
            refused |= sameAsBad & ~DataClauseKinds.EntryRoleClauses;   // reported whole, dropped as DESCRIPTION clauses only
        }
        if ((written & DataClauseKind.Type) != 0
            && (written & ~(DataClauseKind.Type | DataClauseKinds.TypeCoPermitted)) is var typeBad
            && typeBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticCatalog.TypeEntryRule, $"{entryWhere}: the TYPE clause shall not be "
                + "specified in the same data description entry with any clauses except BASED, CLASS, CONSTANT "
                + "RECORD, DEFAULT, DESTINATION, entry-name, EXTERNAL, GLOBAL, INVALID, level-number, OCCURS, "
                + "PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS, VALUE, and VARYING (ISO §2023:13.16.3 SR14); "
                + $"this entry also specifies {DataClauseKinds.Name(typeBad)}");
            refused |= typeBad & ~DataClauseKind.SameAs;
        }
        return refused;
    }

    /// <summary>The clauses whose POSITION in the entry the standard fixes — "shall immediately follow the
    /// entry-name clause" — each with the rule that says so and the code it reports under. The REDEFINES row is
    /// §2023:13.18.44.3 SR1 (restated by §2023:13.16.3 SR4); the TYPEDEF row is §2023:13.16.3 SR4 alone, which nothing asked until
    /// kb/Work PB486, so `01 T PIC X(4) IS TYPEDEF.` compiled. §2023:13.16.3 SR4 ends "The remaining clauses may be
    /// written in any order", so this set is closed.</summary>
    private static readonly (DataClauseKind Kind, string Rule, string Rule1985, DiagnosticDescriptor Code)[] LeadingClauses =
    [
        (DataClauseKind.Redefines, "§2023:13.18.44.3 SR1", "§1985:VI.5.10.3 SR1", DiagnosticCatalog.RedefinesEntryRule),
        // TYPEDEF is no 1985 clause: its refusal at 85 is the edition gate's, so the rule is the same text at every edition.
        (DataClauseKind.Typedef, "§2023:13.16.3 SR4", "§2023:13.16.3 SR4", DiagnosticCatalog.DataClausePlacement),
    ];

    /// <summary>§2023:13.16.3 SR4's positional sentences: "The REDEFINES clause, if specified, shall immediately follow
    /// the entry-name clause, if specified; otherwise, the REDEFINES clause shall immediately follow the
    /// level-number. If the TYPEDEF clause is specified, … the TYPEDEF clause shall immediately follow the
    /// entry-name clause." The clause list is free-order (<c>dataDescriptionClause*</c>), so the check is each
    /// clause's ORDINAL in the entry: the entry-name and level-number are not in the list, which makes "immediately
    /// follows" exactly "is its FIRST clause". (A TYPEDEF entry without a data-name is SR15's, asked by
    /// <c>RegisterTypeDecl</c>; REDEFINES beside TYPEDEF is SR3's, so such an entry draws both.)</summary>
    private void ScreenLeadingClausePosition(Core.DataDescriptionEntryContext entry, string? cobolName)
    {
        var clauses = entry.Clauses();
        for (int i = 1; i < clauses.Count; i++)
            foreach (var (kind, rule, rule1985, code) in LeadingClauses)
                if (clauses[i].Kind() == kind)
                    Edition.Error(code, $"'{cobolName ?? "FILLER"}': the {DataClauseKinds.Name(kind)} clause follows "
                        + $"{DataClauseKinds.Name(clauses[0].Kind())} but shall immediately follow the entry-name clause"
                        + (kind == DataClauseKind.Redefines
                            ? ", or the level-number when the entry-name clause is not specified" : "")
                        + $" ({Edition.Edition.CiteRule(rule1985, rule)})");
    }
}

/// <summary>
/// ⛔ <b>THE CLAUSE-SUBJECT RULES — what a clause's SUBJECT must be, asked of its analyzed PICTURE and usage profile</b>
/// (kb/Work PB6448). Each rule is a function of a <see cref="PicInfo"/> and the edition and reads no binder state, so it is
/// a static type of its own and every asker reaches it without the data binder: the data description entry's post-forest
/// screen (<see cref="Passes.CheckClauseSubjectsPass"/>, <see cref="Passes.CheckSignClausesPass"/>) and the report group
/// description entry's walk (<c>ReportSectionBinder.BindReportEntry</c>) ask the same function, so the two entry kinds
/// cannot hold different readings of one rule. Each returns the diagnostic's words when the subject breaks the rule, else
/// null; the asker reports it and drops the clause.
/// </summary>
internal static class ClauseSubjectRules
{
    /// <summary>The BLANK WHEN ZERO clause's subject rules (§2023:13.18.8.3 SR1, SR2; §1985:VI.5.4.3 SR1, SR2): a numeric or
    /// numeric-edited item of usage display (or national, from 2002).</summary>
    public static string? BlankWhenZeroViolation(PicInfo pic, EditionInfo edition)
    {
        if (pic.Category is not (PicCategory.Numeric or PicCategory.NumericEdited))
            return edition.Cite(
                    "the BLANK WHEN ZERO clause can be specified only for an elementary item whose PICTURE is specified as numeric or "
                    + "numeric edited (§1985:VI.5.4.3 SR1)",
                    "the BLANK WHEN ZERO clause may be specified only for an elementary item described by its picture "
                    + "character-string as category numeric-edited or as numeric without the picture symbol 'S' (ISO §2023:13.18.8.3 SR1)")
                + $" — this item is of category {ItemCategory.CategoryName(pic)}";
        if (!UsageFamilies.IsDisplayOrNational(pic.Usage))
            return edition.Cite(
                    "the numeric or numeric edited data description entry to which the BLANK WHEN ZERO clause applies must be described, "
                    + "either implicitly or explicitly, as USAGE IS DISPLAY (§1985:VI.5.4.3 SR2)",
                    "the subject of a BLANK WHEN ZERO clause shall be implicitly or explicitly described as usage display or usage "
                    + "national (ISO §2023:13.18.8.3 SR2)")
                + $" — this item's usage is {UsageFamilies.UsageWord(pic.Usage)}";
        return null;
    }

    /// <summary>§1985:VI.5.14.3 SR6 — "The BLANK WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not
    /// be specified for data items whose usage is INDEX." The other four are refused at every edition (a usage-INDEX item
    /// has no category either of them admits, and its PICTURE and VALUE are barred by their own rules); SYNCHRONIZED is the
    /// one that was not, because the 2002 and later texts state no usage exclusion for it and leave an index item's alignment
    /// to the implementor (§2002:13.16.58.3 GR9). So the rule is asked of the edition (kb/Work PB5189); the usage is the
    /// item's, written or inherited (§1985:VI.5.14.4 GR1).</summary>
    public static string? SynchronizedViolation(PicInfo pic, int dialectLevel) =>
        dialectLevel < 2002 && pic.Usage is Usage.Index
            ? "the SYNCHRONIZED clause must not be specified for a data item whose usage is INDEX (§1985:VI.5.14.3 SR6: "
                + "\"The BLANK WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not be specified for data items "
                + "whose usage is INDEX\")"
            : null;

    /// <summary>The JUSTIFIED clause's subject rule (§2023:13.18.32.3 SR3; §1985:VI.5.6.3 SR3): an alphabetic, alphanumeric,
    /// boolean or national item.</summary>
    public static string? JustifiedViolation(PicInfo pic, EditionInfo edition)
    {
        if (pic.Category is not (PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean)
            || pic.EditMask is not null)
            return "the JUSTIFIED clause may be specified only for a data item whose category is alphabetic, "
                + $"alphanumeric, boolean, or national ({edition.CiteRule("§1985:VI.5.6.3 SR3", "§2023:13.18.32.3 SR3")}) — this item is of category "
                + ItemCategory.CategoryName(pic);
        return null;
    }

    /// <summary>⛔ THE ONE ELEMENTARY-SUBJECT TEST for the SIGN clause, read by the data description entry
    /// (<see cref="CheckSignClausesPass.Run"/>) and the report group description entry (<c>ReportSectionBinder.BindReportEntry</c>) alike:
    /// SR1's first two bullets are one test — "a numeric … entry whose picture character-string contains the
    /// symbol 'S'" — and SR2 names "an elementary item" of either kind. Null when legal, or when the entry's
    /// PICTURE was itself refused (a recovery profile answers no question about the source).</summary>
    /// <param name="pic">The entry's analyzed PICTURE / usage profile, its usage already inherited.</param>
    /// <param name="pictureText">The picture character-string the entry WROTE (null when none).</param>
    /// <param name="entryKind">"data description entry" / "report group description entry", for the message.</param>
    /// <param name="reportGroup">Whether the entry is a report group description entry: COBOL-85 states the two rules once for the
    /// Nucleus's data description entry (§1985:VI.5.12.3) and once for the Report Writer's (§1985:XIII.3.17.3), and the message
    /// cites the one of the entry's own module (kb/Work PB5993).</param>
    public static string? SignClauseElementaryDefect(PicInfo? pic, string? pictureText, string entryKind, EditionInfo edition,
        bool reportGroup)
    {
        if (pic is null || pic.IsRecovery) return null;
        // SR1 — the PICTURE character-string describes a signed numeric item, and it was WRITTEN (a PICTURE-less signed
        // usage such as BINARY-LONG SIGNED or FLOAT-LONG has no character-string to hold an S). The rule asks the PICTURE,
        // not the item's category: at --std 85 BLANK WHEN ZERO makes PIC S9(5) numeric edited (§1985:VI.5.4.4 GR2) and the
        // PICTURE still contains the 'S', and Table 1 of §1985:XIII.3.9.3 SR11 marks SIGN and BLANK WHEN ZERO permitted
        // together (kb/Work PB5790). The 2002 and later texts refuse that PICTURE under the BLANK WHEN ZERO rule first.
        if (!pic.PictureIsSignedNumeric || pictureText is null)
            return $"the SIGN clause may be specified for an elementary {entryKind} only when it is numeric and its "
                + $"picture character-string contains the symbol 'S' ({edition.CiteRule(reportGroup ? "§1985:XIII.3.17.3 SR1" : "§1985:VI.5.12.3 SR1", "§2023:13.18.52.3 SR1")}) — this entry "
                + (pictureText is null
                    ? $"has no PICTURE clause (USAGE {UsageFamilies.UsageWord(pic.Usage)})"
                    : pic.Category is PicCategory.Numeric
                        ? $"is numeric but PICTURE {pictureText} has no 'S'"
                        : $"is of category {ItemCategory.CategoryName(pic)} (PICTURE {pictureText})");
        // SR2 — the usage of the elementary subject, written or inherited (§2023:13.18.60.4 GR1).
        if (pic.Usage is not (Usage.Display or Usage.National))
            return "the usage of an elementary item for which the SIGN clause is specified shall be "
                + edition.Cite("display", "display or national") + " ("
                + edition.CiteRule(reportGroup ? "§1985:XIII.3.17.3 SR2" : "§1985:VI.5.12.3 SR2", "§2023:13.18.52.3 SR2")
                + $") — this entry's usage is {UsageFamilies.UsageWord(pic.Usage)}";
        return null;
    }
}
