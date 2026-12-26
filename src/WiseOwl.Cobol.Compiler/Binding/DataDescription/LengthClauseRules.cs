// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;
/// <summary>
/// The ANY LENGTH clause (ISO §2023:13.18.2) and the DYNAMIC LENGTH clause (§2023:13.18.19): the shape of the entry that writes one and what may
/// stand beside it (§2023:13.16.3 SR17, SR18). A violation clears the flag, so the item binds as ordinary storage under an already-failed
/// compile. The two rules state one permitted list, which is one constant (<see cref="DataClauseKinds.LengthClauseCoPermitted"/>).
/// </summary>
internal sealed class LengthClauseRules(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>ANY LENGTH declaration-shape validation (ISO §2023:13.18.2; the COBOL1542 SR band). The SR2/SR3/SR4 PLACEMENT rules
    /// (linkage-only, elementary, unit kind, formal/RETURNING reference) need unit-level facts and live in the post-bind
    /// sweep: ProcedureHeaderBinder.SweepAnyLength, asked when the header is bound and again of the composed forest.
    /// Below COBOL-2002 the clause is no clause of the edition: its gate (ParseArm) is the one report, none of its rules
    /// is asked, and the entry binds as ordinary storage (the gate first and alone; kb/Work PB7430).</summary>
    internal void ApplyAnyLength(DataItem item, EntryClauses clauses)
    {
        bool anyLengthWritten = clauses.IsAnyLength;
        if (clauses.IsAnyLength && Edition.GateRefuses(Constructs.AnyLengthClause2002)) clauses.IsAnyLength = false;
        if (clauses.IsAnyLength)
        {
            // §2023:13.18.2.3 SR1: a PICTURE clause shall be specified, and its character-string shall be ONE
            // instance of the picture symbol 'N', 'X', or '1' — a repetition factor of 1 in any spelling (`X(01)`,
            // a constant-name) is still one instance (§2023:13.18.40.3 SR6). Checked on the WRITTEN character-string —
            // category+length cannot distinguish 'A' — by the ONE predicate DYNAMIC LENGTH SR1 also asks
            // (PictureCharacterString.IsSingleInstance).
            if (!PictureCharacterString.IsSingleInstance(clauses.PictureText, "NX1"))
            {
                Edition.Error(DiagnosticCatalog.AnyLengthPictureForm, $"{clauses.Where}: the ANY LENGTH clause requires a PICTURE whose "
                    + "character-string is exactly one instance of the picture symbol 'N', 'X', or '1' "
                    + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.16.2.2 SR4", "§2023:13.18.2.3 SR1", y2014: "§2014:13.18.2.2 SR1")}"
                    + $"{(clauses.PictureText is null ? "; no PICTURE clause is specified" : $"; PICTURE {clauses.PictureText}")})");
                clauses.IsAnyLength = false;
            }
            // §2023:13.16.3 SR17: with ANY LENGTH the only other clauses permitted are level-number, entry-name,
            // PICTURE, USAGE, and VALUE — reject every other WRITTEN clause loud, never a half-shaped item.
            // ⛔ Over the written clause set. An `||` chain of ten decode flags would
            // still not see ALIGNED, CONSTANT RECORD, DYNAMIC LENGTH, GLOBAL, GROUP-USAGE, PROPERTY,
            // SAME AS, SELECT WHEN or the validation clauses — nine of the fourteen clauses SR17 excludes.
            // ⛔ COBOL-2002 PERMITS NO VALUE: §2002:13.14.2 SR16 lists only level-number, entry-name, PICTURE and
            // USAGE; the VALUE clause joins the list from 2014 (§2014:13.16.2 SR17), DialectBehavior.AnyLengthAdmitsValue.
            else if ((clauses.Written & ~(DataClauseKind.AnyLength | AnyLengthCoPermitted)) is var alBad && alBad != DataClauseKind.None)
            {
                RefuseAnyLengthCompany(clauses.Where, $"this entry also specifies {DataClauseKinds.Name(alBad)}");
                clauses.IsAnyLength = false;
            }
            // §2023:13.18.2.3 SR2 (the level half — checkable right here): an elementary LEVEL 1 entry only
            // (a 77 item is not a level-1 entry; the elementary/section/unit halves are the sweeps' job).
            else if (clauses.Level is not 1)
            {
                Edition.Error(DiagnosticCatalog.AnyLengthPlacement, $"{clauses.Where}: the ANY LENGTH clause may be specified only in an "
                    + "elementary level 1 entry in the linkage section (ISO " + Edition.Edition.CiteFrom2002("§2002:13.16.2.2 SR1", "§2023:13.18.2.3 SR2", y2014: "§2014:13.18.2.2 SR2") + ")");
                clauses.IsAnyLength = false;
            }
        }
        item.IsAnyLength = clauses.IsAnyLength;
        if (anyLengthWritten && !clauses.IsAnyLength) item.RefuseLengthClause();
    }

    /// <summary>DYNAMIC LENGTH declaration-shape validation (ISO §2023:8.5.1.10 / §2023:13.18.19; COBOL-2014), and the item's maximum size.
    /// Below COBOL-2014 the clause is its gate's alone (VersionConformancePass ParseArm.VisitDynamicLengthClause), as ANY LENGTH's is
    /// (kb/Work PB7430).</summary>
    internal void ApplyDynamicLength(DataItem item, EntryClauses clauses)
    {
        bool dynamicLengthWritten = clauses.IsDynamicLength;
        if (clauses.IsDynamicLength && Edition.GateRefuses(Constructs.DynamicLengthItem2014)) clauses.IsDynamicLength = false;
        DynamicLengthStructure? dynStructure = null;
        if (clauses.IsDynamicLength) ScreenDynamicLength(clauses, out dynStructure);
        item.IsDynamicLength = clauses.IsDynamicLength;
        if (dynamicLengthWritten && !clauses.IsDynamicLength) item.RefuseLengthClause();
        if (clauses.IsDynamicLength)
        {
            // §2023:8.5.1.10.1 — the item's MAXIMUM SIZE "is smallest of" the LIMIT phrase value, the largest
            // integer storable in the PREFIXED usage, and the maximum permitted by the implementor. The PREFIXED
            // candidate is the length field of the dynamic-length-structure-name the clause names, when that
            // structure has a PREFIXED phrase. The rule is written ONCE, in
            // CobolDynString.MaxSizeOf, so the binder, the emitters and the two runtime helpers all see the same
            // real bound — never a "no LIMIT" sentinel.
            if (clauses.LengthLimit is { } limitAsked && limitAsked > CobolDynString.MaxLength)
                Edition.Warning(DiagnosticCatalog.DynLengthLimitAboveImplementorMaximum,
                    $"{clauses.Where}: the DYNAMIC LENGTH clause's LIMIT phrase specifies {clauses.LengthLimitText} "
                    + $"characters, above this implementation's maximum of {CobolDynString.MaxLength}; the maximum "
                    + $"size of the item is therefore {CobolDynString.MaxLength} characters ({Edition.Edition.CiteRuleFrom2014("§2014:8.5.1.7", "§2023:8.5.1.10.1")})");
            item.DynMaxSize = CobolDynString.MaxSizeOf(clauses.LengthLimit, dynStructure?.PrefixedMaximum);
            item.DynStructure = dynStructure;
        }
    }

    /// <summary>The rules of a DYNAMIC LENGTH clause, in order; the first one broken is reported and the clause is cleared.
    /// <paramref name="dynStructure"/> is the SPECIAL-NAMES declaration that dynamic-length-structure-name-1 resolves to (§2023:13.18.19.3
    /// SR2).</summary>
    private void ScreenDynamicLength(EntryClauses clauses, out DynamicLengthStructure? dynStructure)
    {
        dynStructure = null;
        // §2023:13.18.19.3 SR1: a PICTURE clause shall be specified and its character-string shall be exactly ONE
        // instance of the picture symbol 'N' or 'X'. A count of 1 in ANY spelling is still one instance —
        // `X`, `X(1)`, `X(01)`, `N(001)` all denote one position — asked of the ONE predicate ANY LENGTH SR1
        // also asks (PictureCharacterString.IsSingleInstance). Unlike ANY LENGTH (§2023:13.18.2.3 SR1),
        // the boolean symbol '1' is NOT permitted, so a dynamic-length item is alphanumeric or national only ("The
        // picture symbol determines the class", §2023:13.18.19.4 GR1).
        if (!PictureCharacterString.IsSingleInstance(clauses.PictureText, "NX"))
        {
            Edition.Error(DiagnosticCatalog.DynamicLengthPictureForm, $"{clauses.Where}: the DYNAMIC LENGTH clause requires a PICTURE whose "
                + "character-string is exactly one instance of the picture symbol 'N' or 'X' "
                + $"({Edition.Edition.CiteRuleFrom2014("§2014:13.18.19.2 SR1", "§2023:13.18.19.3 SR1")}{(clauses.PictureText is null ? "; no PICTURE clause is specified" : $"; PICTURE {clauses.PictureText}")})");
            clauses.IsDynamicLength = false;
        }
        // §2023:13.18.19.3 SR2: "If dynamic-length-structure-name-1 is specified, it shall correspond to a
        // dynamic-length-structure-name specified in the DYNAMIC LENGTH STRUCTURE clause in the SPECIAL-NAMES
        // paragraph" — this source element's, or a containing one's (§2023:8.4.6.1; ConfigurationStep). The name
        // is resolved, never refused as "not yet supported".
        else if (clauses.LengthStructureName is not null
                 && (dynStructure = Symbols.Identify(clauses.LengthStructureAt!, NameClasses.DynamicLengthStructure, report: true)?.Symbol) is null)
        {
            Edition.Error(DiagnosticCatalog.DynamicLengthStructureReference, $"{clauses.Where}: the DYNAMIC LENGTH "
                + $"clause names '{clauses.LengthStructureName}', which is not a dynamic-length-structure-name "
                + $"declared by a DYNAMIC LENGTH STRUCTURE clause in the SPECIAL-NAMES paragraph ({Edition.Edition.CiteRuleFrom2014("§2014:13.18.19.2 SR2", "§2023:13.18.19.3 SR2")})");
            clauses.IsDynamicLength = false;
        }
        // §2023:13.18.19.3 SR4: "If the LIMIT phrase and dynamic-structure-name-1 are both specified, integer-1 shall
        // not be greater than the maximum length associated with dynamic-length-structure-name-1" — the
        // structure's length-field capacity, bounded by the implementor maximum (DynamicLengthStructure.MaximumLength).
        else if (dynStructure is not null && clauses.LengthLimit is { } limit4 && limit4 > dynStructure.MaximumLength)
        {
            Edition.Error(DiagnosticCatalog.DynamicLengthStructureReference, $"{clauses.Where}: the DYNAMIC LENGTH "
                + $"clause's LIMIT phrase specifies {clauses.LengthLimitText} characters, more than the "
                + $"{dynStructure.MaximumLength} associated with dynamic-length-structure-name '{dynStructure.Name}' "
                + $"({Edition.Edition.CiteRuleFrom2014("§2014:13.18.19.2 SR4", "§2023:13.18.19.3 SR4")})");
            clauses.IsDynamicLength = false;
        }
        // §2023:13.16.3 SR18: with DYNAMIC LENGTH the ONLY other clauses permitted are level-number, entry-name,
        // PICTURE, USAGE, and VALUE — reject every other WRITTEN clause loud, never a half-shaped item.
        // ⛔ Over the written clause set, the SAME constant SR17 uses: the two rules state
        // identical permitted lists, and keeping them as two hand-maintained chains is exactly how they
        // drifted apart (SR18's had fifteen flags to SR17's ten, and both were still short of ALIGNED,
        // GROUP-USAGE, SELECT WHEN and the validation clauses). The written set also retires the `hasGlobal`
        // and `hasProperty` locals, which existed ONLY because GLOBAL and PROPERTY bind post-build and so
        // escaped an allowlist keyed on decode flags.
        else if ((clauses.Written & ~(DataClauseKind.DynamicLength | DataClauseKinds.LengthClauseCoPermitted))
                 is var dlBad && dlBad != DataClauseKind.None)
        {
            RefuseDynamicLengthCompany(clauses.Where, $"this entry also specifies {DataClauseKinds.Name(dlBad)}");
            clauses.IsDynamicLength = false;
        }
    }

    /// <summary>§2023:13.16.3 SR17's refusal, of an entry that writes ANY LENGTH (<see cref="DataEntryBinder.BindEntry"/>) or takes it from a SAME AS clause
    /// (<see cref="ScreenComposedLengthClause"/>); <paramref name="fault"/> names the clause that may not stand beside it.</summary>
    private void RefuseAnyLengthCompany(string entryWhere, string fault) =>
        Edition.Error(DiagnosticCatalog.AnyLengthOtherClauses, $"{entryWhere}: with the ANY LENGTH clause the only other clauses "
            + Edition.Edition.Cite(
                "",   // unreachable: ANY LENGTH's own edition gate refuses it at COBOL-85
                "permitted are level-number, entry-name, PICTURE, USAGE, and VALUE (ISO §2023:13.16.3 SR17)",
                y2002: "permitted are level-number, entry-name, PICTURE, and USAGE (ISO §2002:13.14.2 SR16)",
                y2014: "permitted are level-number, entry-name, PICTURE, USAGE, and VALUE (ISO §2014:13.16.2 SR17)")
            + $"; {fault}");

    /// <summary>§2023:13.16.3 SR18's refusal, the DYNAMIC LENGTH twin of <see cref="RefuseAnyLengthCompany"/>.</summary>
    private void RefuseDynamicLengthCompany(string entryWhere, string fault) =>
        Edition.Error(DiagnosticCatalog.DynamicLengthOtherClauses, $"{entryWhere}: with the DYNAMIC LENGTH clause the only other clauses "
            + $"permitted are level-number, entry-name, PICTURE, USAGE, and VALUE ({Edition.Edition.CiteRuleFrom2014("§2014:13.16.2 SR18", "§2023:13.16.3 SR18")}); {fault}");

    /// <summary>SR17 and SR18 of the entry a SAME AS clause composes: the clause acts "as though the data description identified by
    /// data-name-1 had been coded in place" of it (§2023:13.18.49.4 GR1), so the clauses the subject writes beside SAME AS
    /// (<see cref="DataClauseKinds.SameAsCoPermitted"/>) stand beside the ANY LENGTH or DYNAMIC LENGTH clause it brings in. No TYPE clause
    /// brings one to its subject, because neither may be written beside TYPEDEF (the same two rules).
    /// CONSTANT RECORD beside either clause is SR13's own refusal (<c>CheckConstantRecordSubtreesPass</c>).</summary>
    internal void ScreenComposedLengthClause(DataItem subject, string targetName)
    {
        if (!subject.IsAnyLength && !subject.IsDynamicLength) return;
        var beside = ((subject.Written?.Kinds ?? DataClauseKind.None) & (DataClauseKind.External | DataClauseKind.Global))
            | (subject.Occurs is not null || subject.OccursSpec is not null ? DataClauseKind.Occurs : DataClauseKind.None);
        if (beside == DataClauseKind.None) return;
        string where = $"data item '{subject.DisplayName}'";
        string fault = $"this entry also specifies {DataClauseKinds.Name(beside)}, beside the clause that SAME AS '{targetName}' brings in";
        if (subject.IsAnyLength)
        {
            RefuseAnyLengthCompany(where, fault);
            subject.RefuseLengthClause();
        }
        else
        {
            RefuseDynamicLengthCompany(where, fault);
            subject.RefuseLengthClause();
        }
    }

    /// <summary>The clauses an ANY LENGTH entry may write besides the level-number, the entry-name and the ANY LENGTH clause, in the
    /// edition in force: <see cref="DataClauseKinds.LengthClauseCoPermitted"/> (PICTURE, USAGE and VALUE) from COBOL-2014
    /// (§2014:13.16.2 SR17, §2023:13.16.3 SR17), without VALUE at COBOL-2002 (§2002:13.14.2 SR16).</summary>
    private DataClauseKind AnyLengthCoPermitted =>
        DialectBehaviors.IsActive(DialectBehavior.AnyLengthAdmitsValue, Edition.DialectLevel)
            ? DataClauseKinds.LengthClauseCoPermitted
            : DataClauseKinds.LengthClauseCoPermitted & ~DataClauseKind.Value;
}
