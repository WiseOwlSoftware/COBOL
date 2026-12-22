// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Compiler.Binding;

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

    /// <summary>⛔ §2023:13.16.3 SR12 and SR14 — THE REFERENCE-COMPOSITION SCREEN, the twin pair over the WRITTEN clause set:
    /// a SAME AS or TYPE clause shall share its entry with only the clauses
    /// <see cref="DataClauseKinds.SameAsCoPermitted"/> / <see cref="DataClauseKinds.TypeCoPermitted"/> name. Returns
    /// the clauses REFUSED, one diagnostic per violated rule, and the caller DROPS each refused clause's effect
    /// (the <see cref="ScreenClausePlacement"/> discipline).
    /// <para>⛔ <b>The recovery drops the co-clauses and KEEPS the reference</b>. The entry's
    /// description is the referenced one (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1/GR2), and it is the co-clause that is
    /// wrong, so the written TYPE / SAME AS name stays and the entry expands as a legal one would. The former
    /// recovery cleared the REFERENCE: the entry reached the later screens as a PICTURE-less leaf, so
    /// <c>01 X TYPE T ALIGNED.</c> drew COBOL1942 and COBOL0881 beside the one real refusal, COBOL2150. Dropping the
    /// co-clause is also what makes <c>CopyEntryDescription</c>'s receiver-wins copy (<c>to.Pic ??= from.Pic</c>)
    /// safe: the subject owns none of the clauses that copy carries — an illegal PICTURE / USAGE /
    /// REDEFINES cannot DISCARD the type's declared description.</para>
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
        // A clause the edition lacks is its gate's alone (kb/Work PB7430): its composition rule is not asked.
        if ((written & DataClauseKind.SameAs) != 0 && !Edition.GateRefuses(Constructs.SameAsClause2002)
            && (written & ~(DataClauseKind.SameAs | DataClauseKinds.SameAsCoPermitted)) is var sameAsBad
            && sameAsBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticCatalog.SameAsEntryRule, $"{entryWhere}: the SAME AS clause shall not be "
                + "specified in the same data description entry with any clauses except CONSTANT RECORD, "
                + "entry-name, EXTERNAL, GLOBAL, level-number, and OCCURS (ISO " + Edition.Edition.CiteFrom2002("§2002:13.14.2 SR12", "§2023:13.16.3 SR12", y2014: "§2014:13.16.2 SR12") + "); this entry also "
                + $"specifies {DataClauseKinds.Name(sameAsBad)}");
            refused |= sameAsBad & ~DataClauseKinds.EntryRoleClauses;   // reported whole, dropped as DESCRIPTION clauses only
        }
        if ((written & DataClauseKind.Type) != 0 && !Edition.GateRefuses(Constructs.TypeClause2002)
            && (written & ~(DataClauseKind.Type | DataClauseKinds.TypeCoPermitted)) is var typeBad
            && typeBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticCatalog.TypeEntryRule, $"{entryWhere}: the TYPE clause shall not be "
                + "specified in the same data description entry with any clauses except BASED, CLASS, CONSTANT "
                + "RECORD, DEFAULT, DESTINATION, entry-name, EXTERNAL, GLOBAL, INVALID, level-number, OCCURS, "
                + $"PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS, VALUE, and VARYING ({Edition.Edition.CiteRule("§2023:13.16.3 SR14", "§2023:13.16.3 SR14", y2002: "§2002:13.14.2 SR13", y2014: "§2014:13.16.2 SR14")}); "
                + $"this entry also specifies {DataClauseKinds.Name(typeBad)}");
            refused |= typeBad & ~DataClauseKind.SameAs;
        }
        return refused;
    }

    /// <summary>The clauses whose POSITION in the entry the standard fixes — "shall immediately follow the
    /// entry-name clause" — each with the rule that says so and the code it reports under. The REDEFINES row is
    /// §2023:13.18.44.3 SR1 (restated by §2023:13.16.3 SR4); the TYPEDEF row is §2023:13.16.3 SR4 alone, without which `01 T PIC X(4) IS TYPEDEF.` would compile.
    /// §2023:13.16.3 SR4 ends "The remaining clauses may be
    /// written in any order", so this set is closed.</summary>
    private static readonly (DataClauseKind Kind, string Rule, string Rule1985, string Rule2002, string Rule2014,
        DiagnosticDescriptor Code)[] LeadingClauses =
    [
        (DataClauseKind.Redefines, "§2023:13.18.44.3 SR1", "§1985:VI.5.10.3 SR1", "§2002:13.16.42.2 SR1", "§2014:13.18.44.2 SR1",
            DiagnosticCatalog.RedefinesEntryRule),
        // TYPEDEF is no 1985 clause: its refusal at 85 is the edition gate's, so the rule there is the first one that has it.
        (DataClauseKind.Typedef, "§2023:13.16.3 SR4", "§2002:13.14.2 SR4", "§2002:13.14.2 SR4", "§2014:13.16.2 SR4",
            DiagnosticCatalog.DataClausePlacement),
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
            foreach (var (kind, rule, rule1985, rule2002, rule2014, code) in LeadingClauses)
                if (clauses[i].Kind() == kind)
                    Edition.Error(code, $"'{cobolName ?? "FILLER"}': the {DataClauseKinds.Name(kind)} clause follows "
                        + $"{DataClauseKinds.Name(clauses[0].Kind())} but shall immediately follow the entry-name clause"
                        + (kind == DataClauseKind.Redefines
                            ? ", or the level-number when the entry-name clause is not specified" : "")
                        + $" ({Edition.Edition.CiteRule(rule1985, rule, y2002: rule2002, y2014: rule2014)})");
    }
}
