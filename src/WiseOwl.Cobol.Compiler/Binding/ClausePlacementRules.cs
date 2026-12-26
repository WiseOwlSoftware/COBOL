// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ <b>THE DATA-DESCRIPTION CLAUSE-PLACEMENT SCREEN — one table, two sites, no private copies</b>.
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
/// <c>BindEntry</c> through <see cref="EntryClausePlacement.ScreenClausePlacement"/>, where the level-number, the entry-name, the
/// section and the WRITTEN clause set (<see cref="DataClauseKind"/>) are all known. The
/// <see cref="ClausePlacementKind.ElementaryOnly"/> rows run over the finished forest
/// (<see cref="CheckElementaryOnlyClauses"/>), because whether an entry has subordinates is not known until
/// the entries after it are bound.</para>
///
/// <para><b>Recovery is REFUSAL of the clause, and the refusal is load-bearing.</b> A refused EXTERNAL or GLOBAL
/// clause never reaches the entry's written clauses (<see cref="DataItem.Written"/>), which
/// are the ONLY input of the run-unit re-basing and the global-name registration
/// (<c>CallBindExternalAndGlobal</c>). That keeps an EXTERNAL clause on a
/// REDEFINES entry from folding the redefines ANCHOR onto the external cell and discarding the anchor's VALUE.</para>
///
/// <para><b>The table is total over the clause vocabulary.</b> <see cref="PlacementAnsweredElsewhere"/> names,
/// for every <see cref="DataClauseKind"/> with no row here, where its placement rule IS enforced (or that
/// §2023:13.16.3 states none). <c>DataClausePlacementDriftTests</c> is red when a clause kind is in neither, so a
/// clause added to the grammar forces the question "where may it be written?" rather than inheriting silence.</para>
/// </summary>
internal static class ClausePlacementRules
{
    /// <summary>§2002:13.14.2 SR11 and §2014:13.16.2 SR11, which name SYNCHRONIZED beside the three clauses.</summary>
    private const string ElementaryOnly2002 =
        "The SYNCHRONIZED, PICTURE, JUSTIFIED, and BLANK WHEN ZERO clauses may be specified only for an elementary data item.";

    /// <summary>§2002:13.14.2 SR5 and §2014:13.16.2 SR5, which name TYPEDEF beside REDEFINES and BASED.</summary>
    private const string ExternalNotWith2002 =
        "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES, TYPEDEF, or BASED clause.";

    /// <summary>The rules, in §2023:13.16.3 order where they come from §2023:13.16.3.</summary>
    public static readonly IReadOnlyList<ClausePlacementRule> Rules =
    [
        // §2023:13.18.40.3 SR1 — the PICTURE row predates the table and keeps its own code.
        new(DataClauseKind.Picture, ClausePlacementKind.ElementaryOnly, "§2023:13.18.40.3 SR1",
            "The PICTURE clause may be specified only at the elementary level.",
            DiagnosticCatalog.PictureAtElementaryLevel, "§2002:13.16.38.2 SR1", "§2014:13.18.40.2 SR1",
            Rule1985: "§1985:VI.5.9.3 SR1", Sentence1985: "A PICTURE clause can be specified only at the elementary item level."),
        // §2023:13.16.3 SR11 (restated for JUSTIFIED by §2023:13.18.32.3 SR1). COBOL-85 states it once for the
        // two clauses, with SYNCHRONIZED beside them (§1985:VI.5.3.4 GR1).
        new(DataClauseKind.Justified | DataClauseKind.BlankWhenZero, ClausePlacementKind.ElementaryOnly,
            "§2023:13.16.3 SR11",
            "The PICTURE, JUSTIFIED, and BLANK WHEN ZERO clauses may be specified only for an elementary data item.",
            DiagnosticCatalog.ClauseElementaryOnly, "§2002:13.14.2 SR11", "§2014:13.16.2 SR11",
            Rule1985: "§1985:VI.5.3.4 GR1",
            Sentence2002: ElementaryOnly2002, Sentence2014: ElementaryOnly2002,
            Sentence1985: "The clauses SYNCHRONIZED, PICTURE, JUSTIFIED, and BLANK WHEN ZERO must not be specified except for an elementary data item."),
        // §2023:13.16.3 SR5. The BASED half is a row here, not a private arm of the BASED block.
        new(DataClauseKind.External, ClausePlacementKind.NotWith, "§2023:13.16.3 SR5",
            "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES or "
            + "BASED clause.",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.14.2 SR5", "§2014:13.16.2 SR5",
            Excluded: DataClauseKind.Redefines | DataClauseKind.Based,
            Sentence2002: ExternalNotWith2002, Sentence2014: ExternalNotWith2002,
            // BASED is not in 1985, so its half of the sentence has no 1985 counterpart; the REDEFINES half is IPC SR3.
            Rule1985: "§1985:X.4.3.3 SR3",
            Sentence1985: "The EXTERNAL clause and the REDEFINES clause must not be specified in the same data description entry."),
        // §2023:13.16.3 SR6 with §2023:13.18.27.3 SR1b.
        new(DataClauseKind.Global, ClausePlacementKind.Residence, "§2023:13.16.3 SR6 / §2023:13.18.27.3 SR1b",
            "A data description entry whose level-number is 1 that is specified in the file, working-storage, "
            + "local-storage, or linkage section.",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.14.2 SR6 / §2002:13.16.25.2 SR1b",
            "§2014:13.16.2 SR6 / §2014:13.18.27.2 SR1b",
            Sections: EntrySections.File | EntrySections.WorkingStorage | EntrySections.LocalStorage | EntrySections.Linkage,
            // The GLOBAL clause's own SR1 states both halves at 85, the level and the sections; the data description skeleton's
            // X.4.3.3 SR4 states the level alone, so a GLOBAL record of the communication section cited it wrongly.
            Rule1985: "§1985:X.4.6.3 SR1",
            Sentence1985: "The GLOBAL clause may be specified only in data description entries whose level-number is 01 in the "
                + "File Section or the Working-Storage Section, file description entries, or report description entries."),
        // §2023:13.18.22.3 SR1: the registration scan's `externalLegal` filter is not a second site.
        new(DataClauseKind.External, ClausePlacementKind.Residence, "§2023:13.18.22.3 SR1",
            "The EXTERNAL clause may be specified only in file description entries, in level 1 data description "
            + "entries in the working-storage section, and in level 1 type declarations.",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.16.20.2 SR1", "§2014:13.18.22.2 SR1",
            Sections: EntrySections.WorkingStorage,
            TypeDeclarationInAnySection: true, Rule1985: "§1985:X.4.3.3 SR2",
            Sentence2002: "The EXTERNAL clause may be specified only in file description entries or in record description "
                + "entries in the working-storage section.",
            Sentence2014: "The EXTERNAL clause may be specified only in file description entries or in level 1 data "
                + "description entries in the working-storage section.",
            Sentence1985: "The EXTERNAL clause may be specified only in data description entries in the Working-Storage Section whose level-number is 01."),
        // §2023:13.16.3 SR16. Both sentences in one row: a private arm of the
        // BASED block would hold the level half and leave the SECTION half unasked, so `FD F. 01 R BASED PIC X(10).` would compile — a
        // record area the file subsystem fills, described at once as an unallocated template. The TYPE / SAME AS
        // composed BASED asks the same row (TypeExpansion.ScreenComposedBased, ResidenceFault).
        new(DataClauseKind.Based, ClausePlacementKind.Residence, "§2023:13.16.3 SR16",
            "The BASED clause may be specified only in data description entries in the linkage section, in the "
            + "working-storage section, and in the local-storage section. The level number of such data description "
            + "entries shall be 1 or 77.",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.14.2 SR15", "§2014:13.16.2 SR16",
            Sections: EntrySections.Linkage | EntrySections.WorkingStorage | EntrySections.LocalStorage,
            ResidenceLevels: [1, 77]),
        // §2023:13.16.3 SR21. It is not a private arm of the OO pass, which walks only the object/factory
        // working storage it synthesizes accessors for, so a refusal there would hang on SR1's placement being right.
        new(DataClauseKind.Property, ClausePlacementKind.NotWith, "§2023:13.16.3 SR21",
            "The PROPERTY clause shall not be specified in the same data description entry as: a) a BASED clause, "
            + "b) a TYPEDEF clause.",
            DiagnosticCatalog.PropertyWithBasedOrTypedef, "§2002:13.14.2 SR19", "§2014:13.16.2 SR21", Excluded: DataClauseKind.Based | DataClauseKind.Typedef),
        // §2023:13.18.42.3 SR3's ELEMENTARY half. Its qualification half ("whose name does not require
        // qualification for uniqueness of reference") asks the object's whole name space and is
        // OoDataBinder.BindPropertyClauses'; SR1 (object / factory working storage only) is BindEntry's, because its axis is
        // the source element, not the section.
        new(DataClauseKind.Property, ClausePlacementKind.ElementaryOnly, "§2023:13.18.42.3 SR3",
            "The PROPERTY clause may be specified only for an elementary item whose name does not require "
            + "qualification for uniqueness of reference.",
            DiagnosticCatalog.PropertyClauseRule, "§2002:13.16.40.2 SR3", "§2014:13.18.42.2 SR3"),
        // §2023:13.18.38.3 SR1a). The OCCURS clause's level rule: no table at level 01 or 77 (66 and 88 are
        // the same sentence; they reach the binder as RENAMES / condition-name entries, which carry no OCCURS clause,
        // and the grammar refuses the clause there). Level 01 is the one an entry binder SEES: `01 A PIC X OCCURS 3`
        // compiled as a table. The sibling SR1 b) (an occurs-depending table subordinate to the OCCURS entry) and SR10
        // (seven subscripts) need the finished forest and are OdoResolve's.
        new(DataClauseKind.Occurs, ClausePlacementKind.NotAtLevel, "§2023:13.18.38.3 SR1 a)",
            "The OCCURS clause shall not be specified in a data description entry that: a) Has a level-number of 01, "
            + "66, 77, or 88",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.16.36.2 SR1 a)", "§2014:13.18.38.2 SR1 a)",
            Levels: [1, 66, 77, 88],
            Rule1985: "§1985:VI.5.8.3 SR1",   // the quotation is SR1's lead-in with its item a
            Sentence1985: "The OCCURS clause must not be specified in a data description entry that: a. Has a level-number of 01, 66, 77, or 88"),
        // §2023:13.16.3 SR7. The FD-record half is ScreenFileRecordEntryNames.
        new(DataClauseKind.External | DataClauseKind.Global, ClausePlacementKind.DataNameRequired, "§2023:13.16.3 SR7",
            "The data-name format of the entry-name clause shall be specified for any entry containing the GLOBAL "
            + "or EXTERNAL clause, or for record descriptions associated with a file description entry that "
            + "contains the EXTERNAL or GLOBAL clause.",
            DiagnosticCatalog.DataClausePlacement, "§2002:13.14.2 SR7", "§2014:13.16.2 SR7", Rule1985: "§1985:X.4.3.3 SR5",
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
            [DataClauseKind.AnyLength] = "§2023:13.18.2.3 — ProcedureHeaderBinder.SweepAnyLength (linkage, elementary, level 1)",
            [DataClauseKind.DynamicLength] = "§2023:13.18.19.3 — BindEntry's DYNAMIC LENGTH block",
            [DataClauseKind.GroupUsage] = "§2023:13.18.29.3 SR1 — UsageInheritanceGroup / UsageInheritanceElementary",
            [DataClauseKind.SelectWhen] = "§2023:13.18.51.3 SR1 — DataEntryBinder.BindSelectWhen (level 01, and not the communication section); SR2 - SR6 are ResolveRecordFormatPass's",
            [DataClauseKind.Validation] = "§2023:13.18.64 family — validation clauses have no §2023:13.16.3 placement rule",
            [DataClauseKind.Unrecognized] = "not a clause — refused by name (COBOL1941)",
        };
}
