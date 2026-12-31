// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// Where a clause may stand: on which entry, beside which clauses and at which position of a data description entry's clause list. The rows are
/// <see cref="ClausePlacementRules"/>; the PROPERTY clause's source element and the CONSTANT RECORD clause's company, which no row can state,
/// are asked here too.
/// </summary>
internal sealed class EntryClausePlacement(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>The clause-placement screen of one entry: the table's entry-local rows, EXTERNAL / GLOBAL residence (§2023:13.16.3 SR6,
    /// §2023:13.18.22.3 SR1, §2023:13.18.27.3 SR1b), the data-name format (§2023:13.16.3 SR7) and EXTERNAL×REDEFINES/BASED (§2023:13.16.3 SR5),
    /// then the PROPERTY clause's source element. A refused clause is dropped, so it never reaches the written entry (<see cref="WrittenEntry"/>),
    /// the only input of <c>CallBindExternalAndGlobal</c>'s re-basing and global-name registration. A refused level-number is no level the rules
    /// about one can judge: such a clause is dropped, and only the level-number is reported.</summary>
    internal void ScreenEntry(EntryClauses clauses)
    {
        clauses.PlacementRefused = ScreenClausePlacement(clauses.Written, clauses.LevelRefused ? null : clauses.Level, clauses.IsFiller,
            clauses.Section, clauses.Where,
            () => clauses is { Section: EntrySection.Linkage, CobolName: { } name } && ProcedureHeaderBinder.HeaderNames(clauses.Entry, name));
        if ((clauses.PlacementRefused & DataClauseKind.External) != 0) clauses.External = null;
        if ((clauses.PlacementRefused & DataClauseKind.Property) != 0) clauses.Property = null;   // §2023:13.16.3 SR21: no accessor from a refused clause
        if ((clauses.PlacementRefused & DataClauseKind.Based) != 0) clauses.IsBased = false;      // §2023:13.16.3 SR16: ordinary storage, never a half-based state
        ScreenPropertyPlacement(clauses);
    }

    /// <summary>§2023:13.18.42.3 SR1: "The PROPERTY clause may be specified only in the working-storage section of a factory
    /// definition or an instance definition". Not a table row: the rule's axis is the source
    /// element (object or factory, never a program, function or METHOD), which the placement table's section bits
    /// cannot state. The clause stays recorded (the compile has failed), so the elementary
    /// rule still names a group subject too.
    /// Below COBOL-2002 the PROPERTY clause is its gate's alone: no rule of it is asked, and no accessor is made.</summary>
    private void ScreenPropertyPlacement(EntryClauses clauses)
    {
        if (clauses.Property is not null && Edition.GateRefuses(Constructs.PropertyClause2002)) clauses.Property = null;
        if (clauses.Property is not null
            && !(_d.Oo.IsClassUnit && _d.Oo.BindingMethodScope is null && clauses.Section is EntrySection.WorkingStorage))
        {
            _d.Oo.RefusePropertyPlacement(clauses.Where, !_d.Oo.IsClassUnit ? "a source element that is not a class definition"
                : _d.Oo.BindingMethodScope is not null ? "a method definition"
                : $"the {clauses.Section.Words()} of a class definition");
            clauses.Property = clauses.Property with { PlacementRefused = true };
        }
    }

    /// <summary>The entry-local rows of <see cref="ClausePlacementRules.Rules"/>, applied to one data description
    /// entry. Returns the clauses refused: the caller drops each one's effect, so a refused clause binds as
    /// though it had not been written, under an already-failed compile. One diagnostic per violated rule.</summary>
    /// <param name="written">The clauses the entry writes.</param>
    /// <param name="level">The entry's level-number, or null when it was refused: the rows that admit a clause at certain levels
    /// then have no level to judge, so the clause is dropped and nothing more is reported.</param>
    /// <param name="isFiller">Whether the entry has no data-name (FILLER, or none written).</param>
    /// <param name="section">The section the entry stands in, which decides where EXTERNAL, GLOBAL and the others are
    /// admitted.</param>
    /// <param name="entryWhere">The entry as the message names it.</param>
    /// <param name="headerNames">Whether the procedure division header names the entry. A header passes one item and has no subscript, so no
    /// compatibility mode accepts a table there.</param>
    private DataClauseKind ScreenClausePlacement(DataClauseKind written, int? level, bool isFiller,
        EntrySection section, string entryWhere, Func<bool> headerNames)
    {
        var refused = DataClauseKind.None;
        foreach (var rule in ClausePlacementRules.Rules)
        {
            var subject = written & rule.Clauses;
            if (subject == DataClauseKind.None) continue;
            if (level is null && rule.Kind is ClausePlacementKind.Residence or ClausePlacementKind.NotAtLevel)
            {
                refused |= subject;
                continue;
            }
            if (rule.Fault(written, level ?? 1, isFiller, section) is not { } why) continue;
            bool one = (subject & (subject - 1)) == 0;
            var refusal = DiagnosticArms.DataClausePlacement.ClauseNotAdmittedHere.For(rule.Code).With(entryWhere,
                DataClauseKinds.Name(subject), one ? " is" : "s are", why, rule.SentenceIn(Edition.Edition),
                EditionInfo.Designated(rule.RuleIn(Edition.Edition)));
            bool strict = rule.Relaxed is not null && ((written & rule.StrictBeside) != 0 || rule.StrictIn.HasFlag((EntrySections)(1 << (int)section)) || headerNames());
            if (Edition.Relaxed(strict ? null : rule.Relaxed, refusal)) continue;
            refused |= subject;
        }
        return refused;
    }

    /// <summary>§2023:13.16.3 SR12 and SR14: the reference-composition screen, the twin pair over the written clause set:
    /// a SAME AS or TYPE clause shall share its entry with only the clauses
    /// <see cref="DataClauseKinds.SameAsCoPermitted"/> / <see cref="DataClauseKinds.TypeCoPermitted"/> name. Returns
    /// the clauses refused, one diagnostic per violated rule, and the caller drops each refused clause's effect
    /// (the <see cref="ScreenClausePlacement"/> discipline).
    /// <para><b>The recovery drops the co-clauses and keeps the reference</b>. The entry's
    /// description is the referenced one (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1/GR2), and it is the co-clause that is
    /// wrong, so the written TYPE / SAME AS name stays and the entry expands as a legal one would. Clearing the
    /// reference instead would send the entry to the later screens as a PICTURE-less leaf, so
    /// <c>01 X TYPE T ALIGNED.</c> would draw COBOL1942 and COBOL0881 beside the one real refusal, COBOL2150. Dropping the
    /// co-clause is also what makes <see cref="DescriptionCopier"/>'s receiver-wins copy (<c>to.Pic ??= from.Pic</c>)
    /// safe: the subject owns none of the clauses that copy carries, an illegal PICTURE / USAGE /
    /// REDEFINES cannot discard the type's declared description.</para>
    /// <para><b>What is dropped is the description, never the role.</b> SR12 also names TYPEDEF, BASED and PROPERTY as
    /// refused beside SAME AS, and each is reported, but <see cref="DataClauseKinds.EntryRoleClauses"/> are not part of
    /// the description the copy supplies and a reference to the entry depends on them (<c>01 Y TYPE X</c> needs X's
    /// TYPEDEF; <c>ALLOCATE X</c> needs its BASED): dropping them would move a false diagnostic from the entry to every
    /// reference to it.</para>
    /// <para>When one entry writes both clauses each rule is violated and each is reported, but the recovery keeps
    /// SAME AS (SR12 refuses TYPE, and SR14 does not refuse SAME AS) so the entry still has a description to expand.</para></summary>
    internal DataClauseKind ScreenReferenceComposition(DataClauseKind written, string entryWhere)
    {
        var refused = DataClauseKind.None;
        // A clause the edition lacks is its gate's alone: its composition rule is not asked.
        if ((written & DataClauseKind.SameAs) != 0 && !Edition.GateRefuses(Constructs.SameAsClause2002)
            && (written & ~(DataClauseKind.SameAs | DataClauseKinds.SameAsCoPermitted)) is var sameAsBad
            && sameAsBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticArms.SameAsEntryRule.SameClauseNotSpecifiedSameData, entryWhere, DataClauseKinds.Name(sameAsBad));
            refused |= sameAsBad & ~DataClauseKinds.EntryRoleClauses;   // reported whole, dropped as description clauses only
        }
        if ((written & DataClauseKind.Type) != 0 && !Edition.GateRefuses(Constructs.TypeClause2002)
            && (written & ~(DataClauseKind.Type | DataClauseKinds.TypeCoPermitted)) is var typeBad
            && typeBad != DataClauseKind.None)
        {
            Edition.Error(DiagnosticArms.TypeEntryRule.TypeClauseNotSpecifiedSameData, entryWhere, DataClauseKinds.Name(typeBad));
            refused |= typeBad & ~DataClauseKind.SameAs;
        }
        return refused;
    }

    /// <summary>The clauses whose POSITION in the entry the standard fixes ("shall immediately follow the
    /// entry-name clause") each with the rule that says so and the code it reports under. The REDEFINES row is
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
    /// clause's ordinal in the entry: the entry-name and level-number are not in the list, which makes "immediately
    /// follows" exactly "is its first clause". (A TYPEDEF entry without a data-name is SR15's, asked by
    /// <c>RegisterTypeDecl</c>; REDEFINES beside TYPEDEF is SR3's, so such an entry draws both.)</summary>
    internal void ScreenLeadingClausePosition(Core.DataDescriptionEntryContext entry, string? cobolName)
    {
        var clauses = entry.Clauses();
        for (int i = 1; i < clauses.Count; i++)
            foreach (var (kind, rule, rule1985, rule2002, rule2014, code) in LeadingClauses)
                if (clauses[i].Kind() == kind)
                    Edition.Error(DiagnosticArms.DataClausePlacement.ClauseFollowsImmediatelyFollowEntryName.For(code),
                        cobolName ?? "FILLER", DataClauseKinds.Name(kind), DataClauseKinds.Name(clauses[0].Kind()),
                        kind == DataClauseKind.Redefines
                            ? ", or the level-number when the entry-name clause is not specified" : "",
                        Edition.Edition.CiteRule(rule1985, rule, y2002: rule2002, y2014: rule2014));
    }

    /// <summary>The CONSTANT RECORD clause's company in its own entry (a violation reports and clears the flag, so the item binds as ordinary
    /// storage under an already-failed compile). §2023:13.16.3 SR6: level-01 entries only; SR3: REDEFINES excluded; SR13: ANY LENGTH / BASED /
    /// BLANK WHEN ZERO / SYNCHRONIZED / TYPEDEF excluded same-entry (the subordinate entries, and a clause a TYPE or SAME AS clause brings into
    /// this one, are CheckConstantRecordSubtrees', where the composed description exists); SR13 ¶2: with EXTERNAL, a strongly-typed TYPE clause
    /// is required.</summary>
    internal void ScreenConstantRecord(EntryClauses clauses)
    {
        if (clauses.IsConstantRecord)
        {
            DiagnosticMessage? crViolation =
                clauses.Level != 1
                    ? DiagnosticArms.ConstantRecordRule.ConstantRecordClauseMaySpecifiedOnlyData.With(clauses.Where)
                : clauses.RedefinesTargetName is not null
                    ? DiagnosticArms.ConstantRecordRule.RedefinesNotSpecifiedSameDataDescription.With(clauses.Where)
                // SR13 ¶1 over the written clause set and the one excluded-clause set, not a hand-written `||` chain,
                // which would not stay complete as the grammar grows.
                : (clauses.Written & DataClauseKinds.ConstantRecordExcluded) is var crBad && crBad != DataClauseKind.None
                    ? DiagnosticArms.ConstantRecordRule.AnyLengthBasedBlankWhenZeroDynamic.With(clauses.Where, DataClauseKinds.Name(crBad))
                // ISO §2023:13.16.3 SR13 ¶2 (Annex E.2 item 10): the "EXTERNAL CONSTANT RECORD requires a strong
                // TYPE" requirement is a COBOL-2023 addition; below 2023 the bare external constant record (no TYPE)
                // is accepted (its content initializes per §2023:13.18.15.4 GR1 and is not re-initialized
                // on run-unit re-entry, §2023:11.9.10.4 GR7 / §2023:14.6.2.3.3). A rule, not a construct: EditionInfo
                // states it, and no ConstructRegistry row gates it.
                // The entry a SAME AS clause composes may take the TYPE clause from data-name-1 (TypeExpansion.ScreenExternalConstantRecord).
                : clauses.External is not null && clauses.TypeRefName is null && clauses.SameAs is null && Edition.Edition.ExternalConstantRecordNeedsStrongType
                    ? DiagnosticArms.ConstantRecordRule.ConstantRecordClauseSpecifiedExternalClauseRequires.With(clauses.Where)
                : null;
            if (crViolation is not null)
            {
                Edition.Error(crViolation);
                clauses.IsConstantRecord = false;
            }
        }
    }

    /// <summary>BASED beside REDEFINES (§2023:13.16.3 SR3: mutually exclusive): the flag is cleared, so the item binds as ordinary storage under
    /// an already-failed compile. §2023:13.16.3 SR16 (level 1 or 77, in the linkage, working-storage or local-storage section) and SR5 (beside
    /// EXTERNAL) are rows of the clause-placement table.
    /// <para>A VALUE clause on a BASED entry is legal (its data seeds ALLOCATE … INITIALIZED per §2023:14.9.3.4 GR7's TO-VALUE leg); without
    /// INITIALIZED the allocated content is undefined (GR8), so the space-filled cell is conformant.</para></summary>
    internal void ScreenBasedRedefines(EntryClauses clauses)
    {
        if (!clauses.IsBased || clauses.RedefinesTargetName is null) return;
        Edition.Error(DiagnosticArms.UsageClauseCompatibility.BasedRedefinesMayNotSpecifiedTogether, clauses.Where);
        clauses.IsBased = false;
    }
}
